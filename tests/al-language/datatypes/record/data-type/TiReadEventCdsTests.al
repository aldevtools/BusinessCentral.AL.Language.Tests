// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (69160); TiReadEventKindObjects.al
// Probe (al-runner issue 8238): do reads through a RecordRef raise table events on a TableType = CDS table, and on a CRM
//   or CDS table without a registered table connection?
//   Each test opens by constant number, number from a variable, temporary, temporary with company name, GetTable of a
//   stored record and of a temporary record ('opened' lists the sources 1 to 6 that opened), then makes 55 calls on each
//   opened reference. 'raised' holds the events those calls raised; 'inserted' those of the Insert into a temporary source.
// BC result (measured on BC 27.5, 28.5 and 29.0): no call raises a table event. With no connection only the temporary
//   sources open, and the other three fail with the error text below.
// BC versions: 27 - 29

codeunit 74762 "LT TI Cds Read Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        IsCds: Boolean;
        Raised: Text;
        Errors: Text;
        SeenErrors: List of [Text];
        Opened: Text;
        Inserted: Text;
        Found: Text;
        Calls: Integer;
        Failed: Integer;
        Source: Integer;
        StoredSystemId: Guid;
        StoredRid: RecordId;
        DescNo: Integer;
        AmountNo: Integer;
        LinkNo: Integer;
        V: Variant;

    local procedure Take(): Text
    var
        Log: Codeunit "LT TI Kind Log";
    begin
        exit(Log.Take());
    end;

    // One call: its events go to Raised, its error (once per code and text) to Errors.
    local procedure Note(CallName: Text; Ok: Boolean)
    var
        Events: Text;
        Failure: Text;
    begin
        Calls += 1;
        Events := Take();
        if Events <> '[]' then
            Raised += Format(Source) + ':' + CallName + Events + ';';
        if Ok then
            exit;
        Failed += 1;
        Failure := GetLastErrorCode() + ' | ' + CopyStr(GetLastErrorText(), 1, 160);
        ClearLastError();
        if SeenErrors.Contains(Failure) then
            exit;
        SeenErrors.Add(Failure);
        Errors += Format(Source) + ':' + CallName + ' = ' + Failure + ' ;; ';
    end;

    local procedure Connect()
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'LTTICDS', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTTICDS');
    end;

    local procedure Disconnect()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTTICDS') then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTTICDS');
        if HasTableConnection(TableConnectionType::CRM, 'LTTIKIND') then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTTIKIND');
    end;

    local procedure TableNumber(): Integer
    begin
        if IsCds then
            exit(Database::"LT TI Cds Row");
        exit(Database::"LT TI Crm Row");
    end;

    // One stored row in the connected table.
    local procedure Seed()
    var
        Crm: Record "LT TI Crm Row";
        Cds: Record "LT TI Cds Row";
    begin
        if IsCds then begin
            Cds.DeleteAll();
            Cds.EntityId := CreateGuid();
            Cds.Name := 'Beta';
            Cds.Insert();
        end else begin
            Crm.DeleteAll();
            Crm.EntityId := CreateGuid();
            Crm.Name := 'Beta';
            Crm.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryReadRow(var RecRef: RecordRef)
    begin
        RecRef.Open(TableNumber());
        if RecRef.FindFirst() then begin
            Found := 'yes';
            StoredRid := RecRef.RecordId();
            if Evaluate(StoredSystemId, Format(RecRef.Field(RecRef.SystemIdNo()).Value())) then;
        end;
    end;

    [TryFunction]
    local procedure TryOpen(var RecRef: RecordRef)
    var
        RCrm: Record "LT TI Crm Row";
        RCds: Record "LT TI Cds Row";
        TCrm: Record "LT TI Crm Row" temporary;
        TCds: Record "LT TI Cds Row" temporary;
    begin
        case Source of
            1:
                if IsCds then
                    RecRef.Open(Database::"LT TI Cds Row")
                else
                    RecRef.Open(Database::"LT TI Crm Row");
            2:
                RecRef.Open(TableNumber());
            3:
                RecRef.Open(TableNumber(), true);
            4:
                RecRef.Open(TableNumber(), true, CompanyName());
            5:
                if IsCds then begin
                    if RCds.FindFirst() then;
                    RecRef.GetTable(RCds);
                end else begin
                    if RCrm.FindFirst() then;
                    RecRef.GetTable(RCrm);
                end;
            6:
                if IsCds then
                    RecRef.GetTable(TCds)
                else
                    RecRef.GetTable(TCrm);
        end;
    end;

    [TryFunction]
    local procedure TryInsertTemporary(var RecRef: RecordRef)
    begin
        RecRef.Init();
        RecRef.Insert();
    end;

    // One row or none: a filter on the primary key of the first row, in filter group 2.
    [TryFunction]
    local procedure TryNarrow(var RecRef: RecordRef; OneRow: Boolean)
    var
        PrimaryKey: KeyRef;
        FldRef: FieldRef;
        KeyValue: Variant;
        I: Integer;
    begin
        if not RecRef.FindFirst() then
            exit;
        PrimaryKey := RecRef.KeyIndex(1);
        RecRef.FilterGroup(2);
        for I := 1 to PrimaryKey.FieldCount() do begin
            FldRef := PrimaryKey.FieldIndex(I);
            KeyValue := FldRef.Value();
            if OneRow then
                FldRef.SetRange(KeyValue)
            else
                if I = 1 then
                    FldRef.SetFilter('%1&<>%1', KeyValue);
        end;
        RecRef.FilterGroup(0);
    end;

    // The fields the calls use: the first Text or Code field after field 1, the first number field after it, and the first
    // field with a relation. These tables have no FlowField, Blob or Media field.
    [TryFunction]
    local procedure TryDetect(var RecRef: RecordRef)
    var
        FldRef: FieldRef;
        I: Integer;
        TypeName: Text;
    begin
        DescNo := 0;
        AmountNo := 0;
        LinkNo := 0;
        for I := 1 to RecRef.FieldCount() do begin
            FldRef := RecRef.FieldIndex(I);
            TypeName := Format(FldRef.Type());
            if Format(FldRef.Class()) = 'Normal' then begin
                if (DescNo = 0) and (TypeName in ['Text', 'Code']) and (I > 1) then
                    DescNo := FldRef.Number();
                if (AmountNo = 0) and (TypeName in ['Decimal', 'Integer', 'BigInteger']) and (I > 1) then
                    AmountNo := FldRef.Number();
                if (LinkNo = 0) and (FldRef.Relation() <> 0) then
                    LinkNo := FldRef.Number();
            end;
        end;
        if DescNo = 0 then
            DescNo := RecRef.FieldIndex(1).Number();
    end;

    // Calls 31 to 33 are the CalcField, Blob and Media calls of the other table kinds: nothing to call here.
    [TryFunction]
    local procedure TryCall(No: Integer; var RecRef: RecordRef)
    var
        RCrm: Record "LT TI Crm Row";
        RCds: Record "LT TI Cds Row";
        Dup: RecordRef;
        FldRef: FieldRef;
        Rid: RecordId;
        B: Boolean;
        T: Text;
        N: Integer;
    begin
        case No of
            1:
                B := RecRef.IsEmpty();
            2:
                N := RecRef.Count();
            3:
                N := RecRef.CountApprox();
            4:
                B := RecRef.Find('-');
            5:
                B := RecRef.Find('+');
            6:
                B := RecRef.Find('=');
            7:
                B := RecRef.Find('=><');
            8:
                B := RecRef.FindFirst();
            9:
                B := RecRef.FindLast();
            10:
                B := RecRef.FindSet();
            11:
                N := RecRef.Next();
            12:
                N := RecRef.Next(-1);
            13:
                B := RecRef.FindSet(true);
            14:
                B := RecRef.GetBySystemId(StoredSystemId);
            15:
                B := RecRef.Get(StoredRid);
            16:
                RecRef.SetView(RecRef.GetView());
            17:
                T := RecRef.GetView();
            18:
                B := RecRef.HasFilter();
            19:
                T := RecRef.GetFilters();
            20:
                RecRef.SetRecFilter();
            21:
                FldRef := RecRef.Field(DescNo);
            22:
                FldRef := RecRef.FieldIndex(2);
            23:
                V := RecRef.Field(DescNo).Value();
            24:
                begin
                    FldRef := RecRef.Field(DescNo);
                    FldRef.SetRange(V);
                end;
            25:
                begin
                    FldRef := RecRef.Field(DescNo);
                    FldRef.SetRange(V, V);
                end;
            26:
                begin
                    FldRef := RecRef.Field(DescNo);
                    FldRef.SetRange();
                end;
            27:
                begin
                    FldRef := RecRef.Field(DescNo);
                    FldRef.SetFilter(Format(V));
                end;
            28:
                begin
                    FldRef := RecRef.Field(DescNo);
                    FldRef.SetFilter('%1', V);
                end;
            29:
                begin
                    FldRef := RecRef.Field(DescNo);
                    FldRef.SetFilter('%1|%2', V, V);
                end;
            30:
                T := RecRef.Field(DescNo).GetFilter();
            34:
                if AmountNo <> 0 then begin
                    FldRef := RecRef.Field(AmountNo);
                    FldRef.CalcSum();
                end;
            35:
                if LinkNo <> 0 then
                    N := RecRef.Field(LinkNo).Relation();
            36:
                begin
                    FldRef := RecRef.Field(DescNo);
                    T := Format(FldRef.Name()) + Format(FldRef.Number()) + Format(FldRef.Type()) + Format(FldRef.Length());
                end;
            37:
                RecRef.SetLoadFields(DescNo);
            38:
                RecRef.AddLoadFields(DescNo);
            39:
                B := RecRef.FindFirst();
            41:
                B := RecRef.FindFirst();
            42:
                RecRef.SetPermissionFilter();
            43:
                Rid := RecRef.RecordId();
            44:
                T := RecRef.GetPosition();
            45:
                RecRef.SetPosition(RecRef.GetPosition());
            46:
                T := RecRef.Name + RecRef.Caption + Format(RecRef.Number()) + Format(RecRef.IsTemporary()) + Format(RecRef.FieldCount()) + Format(RecRef.FieldExist(2)) + Format(RecRef.CurrentKeyIndex());
            47:
                N := RecRef.KeyIndex(1).FieldCount();
            48:
                Dup := RecRef.Duplicate();
            49:
                Dup := RecRef;
            50:
                if IsCds then
                    RecRef.SetTable(RCds)
                else
                    RecRef.SetTable(RCrm);
            51:
                RecRef.Reset();
            52:
                RecRef.Init();
            53:
                begin
                    FldRef := RecRef.Field(DescNo);
                    FldRef.Value := V;
                end;
            54:
                begin
                    FldRef := RecRef.Field(DescNo);
                    FldRef.Value := FldRef.Value();
                end;
            55:
                RecRef.Close();
        end;
    end;

    local procedure CallName(No: Integer): Text
    var
        Names: List of [Text];
    begin
        Names := 'IsEmpty,Count,CountApprox,Find -,Find +,Find =,Find =><,FindFirst,FindLast,FindSet,Next,Next -1,FindSet true,GetBySystemId,Get RecordId,SetView,GetView,HasFilter,GetFilters,SetRecFilter,Field,FieldIndex,Value read,SetRange 1,SetRange 2,SetRange 0,SetFilter 1,SetFilter value,SetFilter two,GetFilter,CalcField,CalcField Blob,Media read,CalcSum,Relation,Name Type,SetLoadFields,AddLoadFields,FindFirst loaded,LockTable,FindFirst locked,SetPermissionFilter,RecordId,GetPosition,SetPosition,Number Name,KeyIndex,Duplicate,assign,SetTable,Reset,Init,Value write,Value write back,Close'.Split(',');
        exit(Names.Get(No));
    end;

    local procedure Run(Cds: Boolean; Connected: Boolean; OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        Seeded: Text;
        CallNo: Integer;
        Ok: Boolean;
    begin
        IsCds := Cds;
        Clear(Raised);
        Clear(Errors);
        Clear(SeenErrors);
        Clear(Opened);
        Clear(Inserted);
        Clear(Calls);
        Clear(Failed);
        Disconnect();
        Seeded := 'not needed';
        if Connected then
            Connect();
        Take();
        Found := 'no';
        Clear(StoredRid);
        StoredSystemId := CreateGuid();
        if Connected then begin
            if OneRow then begin
                Seed();
                Seeded := 'ok';
            end;
            Seeded += ' events' + Take();
            Source := 0;
            if TryReadRow(RecRef) then;
            ClearLastError();
            Take();
        end;
        for Source := 1 to 6 do begin
            Clear(RecRef);
            Ok := TryOpen(RecRef);
            Note('Open', Ok);
            if Ok then begin
                Opened += Format(Source);
                Clear(V);
                Ok := TryDetect(RecRef);
                Note('Detect', Ok);
                if (Source in [3, 4, 6]) and OneRow then begin
                    Ok := TryInsertTemporary(RecRef);
                    Calls += 1;
                    Inserted += Format(Source) + Format(Ok) + Take();
                    if not Ok then begin
                        Inserted += CopyStr(GetLastErrorText(), 1, 120);
                        ClearLastError();
                    end;
                end;
                Ok := TryNarrow(RecRef, OneRow);
                Note('Narrow', Ok);
                for CallNo := 1 to 55 do begin
                    if CallNo = 40 then begin
                        // LockTable is not allowed inside a TryFunction of the test container
                        RecRef.LockTable();
                        Ok := true;
                    end else
                        Ok := TryCall(CallNo, RecRef);
                    Note(CallName(CallNo), Ok);
                end;
            end;
        end;
        Disconnect();
        Observer.Observe('seed', Seeded);
        Observer.Observe('row', Found);
        Observer.Observe('opened', Opened);
        Observer.Observe('calls', Format(Calls));
        Observer.Observe('raised', Raised);
        Observer.Observe('inserted', Inserted);
        Observer.Observe('failed', Format(Failed));
        Observer.Observe('errors', Errors);
    end;

    local procedure ExpectNoConnection(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('seed', 'not needed');
        Observer.Expect('row', 'no');
        Observer.Expect('opened', '346');
        Observer.Expect('calls', '177');
        Observer.Expect('raised', '');
        Observer.Expect('inserted', '');
        Observer.Expect('failed', '6');
        Observer.Expect('errors', '1:Open = Argument | Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used. ;; ');
    end;

    [Test]
    procedure Crm_NoConnection_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(false, false, false, Observer);
        ExpectNoConnection(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Cds_NoConnection_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(true, false, false, Observer);
        ExpectNoConnection(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Cds_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(true, true, true, Observer);
        Observer.Expect('seed', 'ok events[Cds.OnBeforeInsert,Cds.OnAfterInsert]');
        Observer.Expect('row', 'yes');
        Observer.Expect('opened', '123456');
        Observer.Expect('calls', '351');
        Observer.Expect('raised', '');
        Observer.Expect('inserted', '3Yes[Cds.OnBeforeInsert,Cds.OnAfterInsert]4Yes[Cds.OnBeforeInsert,Cds.OnAfterInsert]6Yes[Cds.OnBeforeInsert,Cds.OnAfterInsert]');
        Observer.Expect('failed', '0');
        Observer.Expect('errors', '');
        Observer.Verify();
    end;

    [Test]
    procedure Cds_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(true, true, false, Observer);
        Observer.Expect('seed', 'not needed events[]');
        Observer.Expect('row', 'no');
        Observer.Expect('opened', '123456');
        Observer.Expect('calls', '348');
        Observer.Expect('raised', '');
        Observer.Expect('inserted', '');
        Observer.Expect('failed', '0');
        Observer.Expect('errors', '');
        Observer.Verify();
    end;
}
