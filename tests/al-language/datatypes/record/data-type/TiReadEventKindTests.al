// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (69160); TiReadEventKindObjects.al
// Probe (al-runner issue 8238): do reads through a RecordRef raise table events on other kinds of tables?
//   Kinds: table triggers, table extension (same app, and on a Base Application table), FlowField/FlowFilter/Blob/Media,
//   TableType = Temporary, TableType = CRM (test connection), User, Active Session, AllObj.
//   Each test opens by constant number, number from a variable, temporary, temporary with company name, GetTable of a stored
//   and of a temporary record, with one visible row and with none ('<>' = no call raised an event). On a temporary source the
//   one row is inserted into the RecordRef; 'inserted[...]' holds the events of that Insert.
// BC result (measured on BC 27.5, 28.5 and 29.0): no read raises a table event or runs a table trigger on any kind. The
//   controls (writes) raise their events. One other difference: GetBySystemId on a temporary AllObj record answers Yes on
//   BC 27.5 and No on BC 28.5 and 29.0.
// BC versions: 27 - 29

codeunit 74798 "LT TI Kind Read Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Raised: Text;
        Results: Text;
        Calls: Integer;
        StoredSystemId: Guid;
        StoredRid: RecordId;
        CrmId: Guid;
        DescNo: Integer;
        AmountNo: Integer;
        FlowNo: Integer;
        LinkNo: Integer;

    local procedure Take(): Text
    var
        Log: Codeunit "LT TI Kind Log";
    begin
        exit(Log.Take());
    end;

    local procedure Mark(CallName: Text)
    var
        Events: Text;
    begin
        Calls += 1;
        Events := Take();
        if Events <> '[]' then
            Raised += CallName + Events + ';';
    end;

    local procedure Keep(Value: Text)
    begin
        Results += Value + ' ';
    end;

    local procedure CrmConnect()
    begin
        if not HasTableConnection(TableConnectionType::CRM, 'LTTIKIND') then
            RegisterTableConnection(TableConnectionType::CRM, 'LTTIKIND', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTTIKIND');
    end;

    local procedure CrmDisconnect()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTTIKIND') then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTTIKIND');
    end;

    local procedure FieldNumbers(Kind: Integer)
    var
        User: Record User;
        Session: Record "Active Session";
        Obj: Record AllObj;
    begin
        DescNo := 2;
        AmountNo := 3;
        FlowNo := 0;
        LinkNo := 0;
        case Kind of
            2:
                begin
                    FlowNo := 74750;
                    LinkNo := 74751;
                end;
            3:
                begin
                    AmountNo := 74750;
                    FlowNo := 74751;
                    LinkNo := 74752;
                end;
            4:
                begin
                    FlowNo := 7;
                    LinkNo := 8;
                end;
            7:
                begin
                    DescNo := User.FieldNo("Full Name");
                    AmountNo := 0;
                end;
            8:
                begin
                    DescNo := Session.FieldNo("Client Computer Name");
                    AmountNo := 0;
                end;
            9:
                begin
                    DescNo := Obj.FieldNo("Object Name");
                    AmountNo := 0;
                end;
        end;
    end;

    local procedure RemoveDepRows()
    var
        Row: Record "Grounds for Termination";
    begin
        if Row.Get('LTTI') then
            Row.Delete();
        if Row.Get('LTTB') then
            Row.Delete();
        if Row.Get('LTTJ') then
            Row.Delete();
    end;

    // One stored row or none for the tables of this app (and one own row of the Base Application table); empties the log.
    local procedure Setup(Kind: Integer; OneRow: Boolean)
    var
        Trig: Record "LT TI Trig Row";
        Ext: Record "LT TI Ext Host";
        Dep: Record "Grounds for Termination";
        Flow: Record "LT TI Flow Row";
        Child: Record "LT TI Flow Child";
        TempType: Record "LT TI Temp Row";
        Crm: Record "LT TI Crm Row";
        User: Record User;
        Session: Record "Active Session";
        Obj: Record AllObj;
        Content: OutStream;
        Picture: InStream;
    begin
        FieldNumbers(Kind);
        StoredSystemId := CreateGuid();
        Clear(StoredRid);
        case Kind of
            1:
                begin
                    Trig.DeleteAll();
                    Trig.Code := 'B';
                    StoredRid := Trig.RecordId();
                    if OneRow then begin
                        Trig.Description := 'Beta';
                        Trig.Amount := 2;
                        Trig.Insert();
                        StoredSystemId := Trig.SystemId;
                    end;
                end;
            2:
                begin
                    Ext.DeleteAll();
                    Ext.Code := 'B';
                    StoredRid := Ext.RecordId();
                    if OneRow then begin
                        Ext.Description := 'Beta';
                        Ext.Amount := 2;
                        Ext.Insert();
                        StoredSystemId := Ext.SystemId;
                    end;
                end;
            3:
                begin
                    RemoveDepRows();
                    Dep.Code := 'LTTI';
                    StoredRid := Dep.RecordId();
                    if OneRow then begin
                        Dep.Description := 'Beta';
                        Dep."LT TI Dep Amount" := 2;
                        Dep.Insert();
                        StoredSystemId := Dep.SystemId;
                    end;
                end;
            4:
                begin
                    Flow.DeleteAll();
                    Child.DeleteAll();
                    Flow.Code := 'B';
                    StoredRid := Flow.RecordId();
                    if OneRow then begin
                        Child.Code := 'B';
                        Child."Posting Date" := DMY2Date(1, 1, 2026);
                        Child.Amount := 5;
                        Child.Insert();
                        Flow.Description := 'Beta';
                        Flow.Amount := 2;
                        Flow.Content.CreateOutStream(Content);
                        Content.WriteText('content');
                        Flow.Insert();
                        Flow.CalcFields(Content);
                        Flow.Content.CreateInStream(Picture);
                        Flow.Picture.ImportStream(Picture, 'picture');
                        Flow.Modify();
                        StoredSystemId := Flow.SystemId;
                    end;
                end;
            5:
                begin
                    TempType.Code := 'B';
                    StoredRid := TempType.RecordId();
                end;
            6:
                begin
                    CrmConnect();
                    Crm.DeleteAll();
                    CrmId := CreateGuid();
                    Crm.EntityId := CrmId;
                    StoredRid := Crm.RecordId();
                    if OneRow then begin
                        Crm.Name := 'Beta';
                        Crm.Amount := 2;
                        Crm.Insert();
                        CrmId := Crm.EntityId;
                        StoredRid := Crm.RecordId();
                        StoredSystemId := Crm.SystemId;
                    end;
                end;
            7:
                begin
                    if OneRow then begin
                        if User.Get(UserSecurityId()) then
                            StoredSystemId := User.SystemId;
                        User."User Security ID" := UserSecurityId();
                    end else
                        User."User Security ID" := CreateGuid();
                    StoredRid := User.RecordId();
                end;
            8:
                begin
                    Session."Server Instance ID" := ServiceInstanceId();
                    if OneRow then begin
                        if Session.Get(ServiceInstanceId(), SessionId()) then
                            StoredSystemId := Session.SystemId;
                        Session."Session ID" := SessionId();
                    end else
                        Session."Session ID" := -1;
                    StoredRid := Session.RecordId();
                end;
            9:
                begin
                    Obj."Object Type" := Obj."Object Type"::Table;
                    if OneRow then begin
                        if Obj.Get(Obj."Object Type"::Table, Database::"LT TI Trig Row") then
                            StoredSystemId := Obj.SystemId;
                        Obj."Object ID" := Database::"LT TI Trig Row";
                    end else
                        Obj."Object ID" := -1;
                    StoredRid := Obj.RecordId();
                end;
        end;
        Clear(Raised);
        Clear(Results);
        Clear(Calls);
        Take();
    end;

    local procedure SessionIdFieldNo(): Integer
    var
        Session: Record "Active Session";
    begin
        exit(Session.FieldNo("Session ID"));
    end;

    local procedure ServerFieldNo(): Integer
    var
        Session: Record "Active Session";
    begin
        exit(Session.FieldNo("Server Instance ID"));
    end;

    local procedure TableNumber(Kind: Integer): Integer
    begin
        case Kind of
            1:
                exit(Database::"LT TI Trig Row");
            2:
                exit(Database::"LT TI Ext Host");
            3:
                exit(Database::"Grounds for Termination");
            4:
                exit(Database::"LT TI Flow Row");
            5:
                exit(Database::"LT TI Temp Row");
            6:
                exit(Database::"LT TI Crm Row");
            7:
                exit(Database::User);
            8:
                exit(Database::"Active Session");
            9:
                exit(Database::AllObj);
        end;
    end;

    // The platform tables and the Base Application table hold rows of their own: a filter in group 2 leaves one row or none.
    local procedure Narrow(var RecRef: RecordRef; Kind: Integer; OneRow: Boolean)
    var
        FldRef: FieldRef;
    begin
        if not (Kind in [3, 7, 8, 9]) then
            exit;
        RecRef.FilterGroup(2);
        case Kind of
            3:
                begin
                    FldRef := RecRef.Field(1);
                    if OneRow then
                        FldRef.SetRange('LTTI')
                    else
                        FldRef.SetRange('LTNONE');
                end;
            7:
                begin
                    FldRef := RecRef.Field(1);
                    if OneRow then
                        FldRef.SetRange(UserSecurityId())
                    else
                        FldRef.SetRange(CreateGuid());
                end;
            8:
                begin
                    FldRef := RecRef.Field(SessionIdFieldNo());
                    if OneRow then
                        FldRef.SetRange(SessionId())
                    else
                        FldRef.SetRange(-1);
                end;
            9:
                begin
                    FldRef := RecRef.Field(1);
                    FldRef.SetRange(1);
                    FldRef := RecRef.Field(3);
                    if OneRow then
                        FldRef.SetRange(Database::"LT TI Trig Row")
                    else
                        FldRef.SetRange(-1);
                end;
        end;
        RecRef.FilterGroup(0);
    end;

    // Puts the key values of the row into a temporary RecordRef.
    local procedure FillKey(var RecRef: RecordRef; Kind: Integer; KeyText: Text)
    var
        FldRef: FieldRef;
    begin
        case Kind of
            1, 2, 3, 4, 5:
                begin
                    FldRef := RecRef.Field(1);
                    if Kind = 3 then
                        FldRef.Value := CopyStr('LTT' + KeyText, 1, 10)
                    else
                        FldRef.Value := KeyText;
                end;
            6:
                begin
                    FldRef := RecRef.Field(1);
                    FldRef.Value := CrmId;
                end;
            7:
                begin
                    FldRef := RecRef.Field(1);
                    FldRef.Value := UserSecurityId();
                end;
            8:
                begin
                    FldRef := RecRef.Field(ServerFieldNo());
                    FldRef.Value := ServiceInstanceId();
                    FldRef := RecRef.Field(SessionIdFieldNo());
                    FldRef.Value := SessionId();
                end;
            9:
                begin
                    FldRef := RecRef.Field(1);
                    FldRef.Value := 1;
                    FldRef := RecRef.Field(3);
                    FldRef.Value := Database::"LT TI Trig Row";
                end;
        end;
    end;

    local procedure OpenSource(var RecRef: RecordRef; Kind: Integer; Source: Integer; OneRow: Boolean)
    var
        RTrig: Record "LT TI Trig Row";
        RExt: Record "LT TI Ext Host";
        RDep: Record "Grounds for Termination";
        RFlow: Record "LT TI Flow Row";
        RTempType: Record "LT TI Temp Row";
        RCrm: Record "LT TI Crm Row";
        RUser: Record User;
        RSession: Record "Active Session";
        RAllObj: Record AllObj;
        TTrig: Record "LT TI Trig Row" temporary;
        TExt: Record "LT TI Ext Host" temporary;
        TDep: Record "Grounds for Termination" temporary;
        TFlow: Record "LT TI Flow Row" temporary;
        TTempType: Record "LT TI Temp Row" temporary;
        TCrm: Record "LT TI Crm Row" temporary;
        TUser: Record User temporary;
        TSession: Record "Active Session" temporary;
        TAllObj: Record AllObj temporary;
        TableNo: Integer;
        FldRef: FieldRef;
    begin
        TableNo := TableNumber(Kind);
        case Source of
            1:
                begin
        case Kind of
            1:
                RecRef.Open(Database::"LT TI Trig Row");
            2:
                RecRef.Open(Database::"LT TI Ext Host");
            3:
                RecRef.Open(Database::"Grounds for Termination");
            4:
                RecRef.Open(Database::"LT TI Flow Row");
            5:
                RecRef.Open(Database::"LT TI Temp Row");
            6:
                RecRef.Open(Database::"LT TI Crm Row");
            7:
                RecRef.Open(Database::User);
            8:
                RecRef.Open(Database::"Active Session");
            9:
                RecRef.Open(Database::AllObj);
        end;
                    Mark('Open constant');
                end;
            2:
                begin
                    RecRef.Open(TableNo);
                    Mark('Open variable');
                end;
            3, 4:
                begin
                    if Source = 3 then
                        RecRef.Open(TableNo, true)
                    else
                        RecRef.Open(TableNo, true, CompanyName());
                    Mark('Open temporary');
                end;
            5:
                begin
                    case Kind of
                        1:
                            if RTrig.FindFirst() then;
                        2:
                            if RExt.FindFirst() then;
                        3:
                            if RDep.Get('LTTI') then;
                        4:
                            if RFlow.FindFirst() then;
                        5:
                            if RTempType.FindFirst() then;
                        6:
                            if RCrm.FindFirst() then;
                        7:
                            if RUser.Get(UserSecurityId()) then;
                        8:
                            if RSession.Get(ServiceInstanceId(), SessionId()) then;
                        9:
                            if RAllObj.Get(RAllObj."Object Type"::Table, Database::"LT TI Trig Row") then;
                    end;
                    Take();
                    case Kind of
                        1:
                            RecRef.GetTable(RTrig);
                        2:
                            RecRef.GetTable(RExt);
                        3:
                            RecRef.GetTable(RDep);
                        4:
                            RecRef.GetTable(RFlow);
                        5:
                            RecRef.GetTable(RTempType);
                        6:
                            RecRef.GetTable(RCrm);
                        7:
                            RecRef.GetTable(RUser);
                        8:
                            RecRef.GetTable(RSession);
                        9:
                            RecRef.GetTable(RAllObj);
                    end;
                    Mark('GetTable stored');
                end;
            6:
                begin
                    case Kind of
                        1:
                            RecRef.GetTable(TTrig);
                        2:
                            RecRef.GetTable(TExt);
                        3:
                            RecRef.GetTable(TDep);
                        4:
                            RecRef.GetTable(TFlow);
                        5:
                            RecRef.GetTable(TTempType);
                        6:
                            RecRef.GetTable(TCrm);
                        7:
                            RecRef.GetTable(TUser);
                        8:
                            RecRef.GetTable(TSession);
                        9:
                            RecRef.GetTable(TAllObj);
                    end;
                    Mark('GetTable temporary');
                end;
        end;
        if (Source in [3, 4, 6]) and OneRow then begin
            if Kind = 3 then
                FillKey(RecRef, Kind, 'I')
            else
                FillKey(RecRef, Kind, 'B');
            FldRef := RecRef.Field(DescNo);
            FldRef.Value := 'Beta';
            Mark('assign before Insert');
            RecRef.Insert();
            Keep('inserted' + Take());
        end;
        Narrow(RecRef, Kind, OneRow);
        Mark('FilterGroup');
    end;

    local procedure ReadCalls(var RecRef: RecordRef; Kind: Integer)
    var
        RTrig: Record "LT TI Trig Row";
        RExt: Record "LT TI Ext Host";
        RDep: Record "Grounds for Termination";
        RFlow: Record "LT TI Flow Row";
        RTempType: Record "LT TI Temp Row";
        RCrm: Record "LT TI Crm Row";
        RUser: Record User;
        RSession: Record "Active Session";
        RAllObj: Record AllObj;
        Dup: RecordRef;
        FldRef: FieldRef;
        Rid: RecordId;
        V: Variant;
        T: Text;
        N: Integer;
    begin
        Keep(Format(RecRef.IsEmpty()));
        Mark('IsEmpty');
        Keep(Format(RecRef.Count()));
        Mark('Count');
        N := RecRef.CountApprox();
        Mark('CountApprox');
        Keep(Format(RecRef.Find('-')));
        Mark('Find -');
        Keep(Format(RecRef.Find('+')));
        Mark('Find +');
        Keep(Format(RecRef.Find('=')));
        Mark('Find =');
        Keep(Format(RecRef.Find('=><')));
        Mark('Find =><');
        Keep(Format(RecRef.FindFirst()));
        Mark('FindFirst');
        Keep(Format(RecRef.FindLast()));
        Mark('FindLast');
        Keep(Format(RecRef.FindSet()));
        Mark('FindSet');
        Keep(Format(RecRef.Next()));
        Mark('Next');
        Keep(Format(RecRef.Next(-1)));
        Mark('Next -1');
        Keep(Format(RecRef.FindSet(true)));
        Mark('FindSet true');
        Keep(Format(RecRef.GetBySystemId(StoredSystemId)));
        Mark('GetBySystemId');
        Keep(Format(RecRef.Get(StoredRid)));
        Mark('Get RecordId');
        if Kind in [1, 2, 3, 4, 5] then
            RecRef.SetView('SORTING(Code) WHERE(Code=FILTER(A..Z))')
        else
            RecRef.SetView(RecRef.GetView());
        Mark('SetView');
        T := RecRef.GetView();
        Mark('GetView');
        Keep(Format(RecRef.HasFilter()));
        Mark('HasFilter');
        T := RecRef.GetFilters();
        Mark('GetFilters');
        RecRef.SetRecFilter();
        Mark('SetRecFilter');
        FldRef := RecRef.Field(DescNo);
        Mark('Field');
        FldRef := RecRef.FieldIndex(2);
        Mark('FieldIndex');
        V := FldRef.Value();
        Mark('FieldRef.Value read');
        FldRef := RecRef.Field(DescNo);
        FldRef.SetRange('Beta');
        Mark('FieldRef.SetRange 1');
        FldRef.SetRange('A', 'C');
        Mark('FieldRef.SetRange 2');
        FldRef.SetRange();
        Mark('FieldRef.SetRange 0');
        FldRef.SetFilter('Beta');
        Mark('FieldRef.SetFilter 1');
        FldRef.SetFilter('%1', 'Beta');
        Mark('FieldRef.SetFilter one value');
        FldRef.SetFilter('%1|%2', 'Beta', 'Gamma');
        Mark('FieldRef.SetFilter two values');
        T := FldRef.GetFilter();
        Mark('FieldRef.GetFilter');
        if FlowNo <> 0 then begin
            FldRef := RecRef.Field(FlowNo);
            FldRef.CalcField();
            Keep(Format(FldRef.Value()));
            Mark('FieldRef.CalcField');
        end;
        if Kind = 4 then begin
            FldRef := RecRef.Field(4);
            FldRef.SetRange(DMY2Date(1, 1, 2025), DMY2Date(31, 12, 2025));
            Mark('FlowFilter SetRange');
            FldRef := RecRef.Field(FlowNo);
            FldRef.CalcField();
            Keep(Format(FldRef.Value()));
            Mark('CalcField with FlowFilter');
            FldRef := RecRef.Field(5);
            FldRef.CalcField();
            Mark('CalcField Blob');
            FldRef := RecRef.Field(6);
            V := FldRef.Value();
            Mark('Media read');
        end;
        if AmountNo <> 0 then begin
            FldRef := RecRef.Field(AmountNo);
            FldRef.CalcSum();
            Keep(Format(FldRef.Value()));
            Mark('FieldRef.CalcSum');
        end;
        if LinkNo <> 0 then begin
            FldRef := RecRef.Field(LinkNo);
            Keep(Format(FldRef.Relation()));
            Mark('FieldRef.Relation');
        end;
        FldRef := RecRef.Field(DescNo);
        T := Format(FldRef.Name()) + Format(FldRef.Number()) + Format(FldRef.Type()) + Format(FldRef.Length());
        Mark('FieldRef.Name Number Type Length');
        RecRef.SetLoadFields(DescNo);
        Mark('SetLoadFields');
        if AmountNo <> 0 then
            RecRef.AddLoadFields(AmountNo)
        else
            RecRef.AddLoadFields(DescNo);
        Mark('AddLoadFields');
        Keep(Format(RecRef.FindFirst()));
        Mark('FindFirst after SetLoadFields');
        RecRef.LockTable();
        Mark('LockTable');
        Keep(Format(RecRef.FindFirst()));
        Mark('FindFirst after LockTable');
        RecRef.SetPermissionFilter();
        Mark('SetPermissionFilter');
        Rid := RecRef.RecordId();
        Mark('RecordId');
        T := RecRef.GetPosition();
        Mark('GetPosition');
        RecRef.SetPosition(T);
        Mark('SetPosition');
        Keep(Format(RecRef.Number()) + ' ' + Format(RecRef.IsTemporary()));
        T := RecRef.Name + RecRef.Caption + Format(RecRef.FieldCount()) + Format(RecRef.FieldExist(2)) + Format(RecRef.CurrentKeyIndex());
        Mark('Number Name Caption IsTemporary FieldCount FieldExist CurrentKeyIndex');
        N := RecRef.KeyIndex(1).FieldCount();
        Mark('KeyIndex');
        Dup := RecRef.Duplicate();
        Mark('Duplicate');
        Dup := RecRef;
        Mark('assign RecordRef');
        case Kind of
            1:
                RecRef.SetTable(RTrig);
            2:
                RecRef.SetTable(RExt);
            3:
                RecRef.SetTable(RDep);
            4:
                RecRef.SetTable(RFlow);
            5:
                RecRef.SetTable(RTempType);
            6:
                RecRef.SetTable(RCrm);
            7:
                RecRef.SetTable(RUser);
            8:
                RecRef.SetTable(RSession);
            9:
                RecRef.SetTable(RAllObj);
        end;
        Mark('SetTable');
        RecRef.Reset();
        Mark('Reset');
        RecRef.Init();
        Mark('Init');
        FldRef := RecRef.Field(DescNo);
        FldRef.Value := 'Assigned';
        Mark('FieldRef.Value write Text');
        if Kind in [1, 2, 3, 4, 5] then begin
            FldRef := RecRef.Field(1);
            FldRef.Value := 'Z';
            Mark('FieldRef.Value write Code');
        end;
        if AmountNo <> 0 then begin
            FldRef := RecRef.Field(AmountNo);
            FldRef.Value := 7;
            Mark('FieldRef.Value write Decimal');
        end;
        V := 'Variant';
        FldRef := RecRef.Field(DescNo);
        FldRef.Value := V;
        Mark('FieldRef.Value write Variant');
        RecRef.Close();
        Mark('Close');
    end;

    local procedure RunAll(Kind: Integer; OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        Names: List of [Text];
        Source: Integer;
    begin
        Names.Add('constant');
        Names.Add('variable');
        Names.Add('temporary');
        Names.Add('temporary company');
        Names.Add('GetTable stored');
        Names.Add('GetTable temporary');
        for Source := 1 to 6 do begin
            Clear(RecRef);
            Setup(Kind, OneRow);
            OpenSource(RecRef, Kind, Source, OneRow);
            ReadCalls(RecRef, Kind);
            Observer.Observe(Names.Get(Source) + ' raised', '<' + Raised + '>');
            Observer.Observe(Names.Get(Source) + ' calls', Format(Calls));
            Observer.Observe(Names.Get(Source) + ' results', Results);
        end;
        Cleanup(Kind);
    end;

    local procedure Cleanup(Kind: Integer)
    begin
        if Kind = 3 then
            RemoveDepRows();
        if Kind = 6 then
            CrmDisconnect();
    end;

    // Control: the writes raise their events (stored rows for the tables of this app, else a temporary RecordRef only).
    local procedure Writes(Kind: Integer; Temporary: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Setup(Kind, false);
        RecRef.Open(TableNumber(Kind), Temporary);
        FillKey(RecRef, Kind, 'B');
        Take();
        RecRef.Insert(true);
        Observer.Observe('Insert', Take());
        RecRef.Modify(true);
        Observer.Observe('Modify', Take());
        FldRef := RecRef.Field(DescNo);
        FldRef.Validate('Validated');
        Observer.Observe('Validate', Take());
        case Kind of
            1, 2, 4, 5:
                begin
                    RecRef.Rename('G');
                    Observer.Observe('Rename', Take());
                end;
            3:
                begin
                    RecRef.Rename('LTTJ');
                    Observer.Observe('Rename', Take());
                end;
        end;
        RecRef.Delete(true);
        Observer.Observe('Delete', Take());
        FillKey(RecRef, Kind, 'B');
        RecRef.Insert(false);
        Observer.Observe('Insert false', Take());
        if Kind = 3 then begin
            FldRef := RecRef.Field(1);
            FldRef.SetRange('LTTB');
        end;
        RecRef.DeleteAll(true);
        Observer.Observe('DeleteAll', Take());
        Cleanup(Kind);
    end;

    [Test]
    procedure Trig_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(1, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '55');
        Observer.Expect('constant results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 2 Yes Yes 74740 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '55');
        Observer.Expect('variable results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 2 Yes Yes 74740 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '56');
        Observer.Expect('temporary results', 'inserted[Trig.OnBeforeInsert,Trig.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 0 Yes Yes 74740 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '56');
        Observer.Expect('temporary company results', 'inserted[Trig.OnBeforeInsert,Trig.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 0 Yes Yes 74740 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '55');
        Observer.Expect('GetTable stored results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 2 Yes Yes 74740 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '56');
        Observer.Expect('GetTable temporary results', 'inserted[Trig.OnBeforeInsert,Trig.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 0 Yes Yes 74740 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Trig_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(1, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '55');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74740 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '55');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74740 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '55');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74740 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '55');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74740 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '55');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74740 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '55');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74740 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(2, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '57');
        Observer.Expect('constant results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 1 2 74742 Yes Yes 74742 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '57');
        Observer.Expect('variable results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 1 2 74742 Yes Yes 74742 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '58');
        Observer.Expect('temporary results', 'inserted[Ext.OnBeforeInsert,Ext.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 1 0 74742 Yes Yes 74742 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '58');
        Observer.Expect('temporary company results', 'inserted[Ext.OnBeforeInsert,Ext.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 1 0 74742 Yes Yes 74742 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '57');
        Observer.Expect('GetTable stored results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 1 2 74742 Yes Yes 74742 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '58');
        Observer.Expect('GetTable temporary results', 'inserted[Ext.OnBeforeInsert,Ext.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 1 0 74742 Yes Yes 74742 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(2, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '57');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 74742 No No 74742 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '57');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 74742 No No 74742 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '57');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 74742 No No 74742 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '57');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 74742 No No 74742 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '57');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 74742 No No 74742 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '57');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 74742 No No 74742 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Dep_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(3, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '57');
        Observer.Expect('constant results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 1 2 5217 Yes Yes 5217 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '57');
        Observer.Expect('variable results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 1 2 5217 Yes Yes 5217 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '58');
        Observer.Expect('temporary results', 'inserted[Dep.OnBeforeInsert,Dep.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 1 0 5217 Yes Yes 5217 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '58');
        Observer.Expect('temporary company results', 'inserted[Dep.OnBeforeInsert,Dep.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 1 0 5217 Yes Yes 5217 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '57');
        Observer.Expect('GetTable stored results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 1 2 5217 Yes Yes 5217 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '58');
        Observer.Expect('GetTable temporary results', 'inserted[Dep.OnBeforeInsert,Dep.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 1 0 5217 Yes Yes 5217 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Dep_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(3, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '57');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 5217 No No 5217 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '57');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 5217 No No 5217 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '57');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 5217 No No 5217 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '57');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 5217 No No 5217 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '57');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 5217 No No 5217 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '57');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 5217 No No 5217 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(4, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '61');
        Observer.Expect('constant results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 5 0 2 74745 Yes Yes 74744 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '61');
        Observer.Expect('variable results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 5 0 2 74745 Yes Yes 74744 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '62');
        Observer.Expect('temporary results', 'inserted[Flow.OnBeforeInsert,Flow.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 5 0 0 74745 Yes Yes 74744 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '62');
        Observer.Expect('temporary company results', 'inserted[Flow.OnBeforeInsert,Flow.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 5 0 0 74745 Yes Yes 74744 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '61');
        Observer.Expect('GetTable stored results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes 5 0 2 74745 Yes Yes 74744 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '62');
        Observer.Expect('GetTable temporary results', 'inserted[Flow.OnBeforeInsert,Flow.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 5 0 0 74745 Yes Yes 74744 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(4, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '61');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 0 74745 No No 74744 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '61');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 0 74745 No No 74744 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '61');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 0 74745 No No 74744 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '61');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 0 74745 No No 74744 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '61');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 0 74745 No No 74744 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '61');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 0 0 74745 No No 74744 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure TempType_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(5, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '55');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '55');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '56');
        Observer.Expect('temporary results', 'inserted[TempType.OnBeforeInsert,TempType.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 0 Yes Yes 74746 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '56');
        Observer.Expect('temporary company results', 'inserted[TempType.OnBeforeInsert,TempType.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 0 Yes Yes 74746 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '55');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '56');
        Observer.Expect('GetTable temporary results', 'inserted[TempType.OnBeforeInsert,TempType.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes 0 Yes Yes 74746 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure TempType_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(5, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '55');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '55');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '55');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '55');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '55');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '55');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No Yes 0 No No 74746 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Crm_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(6, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '54');
        Observer.Expect('constant results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No 2 Yes Yes 74747 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '54');
        Observer.Expect('variable results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No 2 Yes Yes 74747 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '55');
        Observer.Expect('temporary results', 'inserted[Crm.OnBeforeInsert,Crm.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No 0 Yes Yes 74747 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '55');
        Observer.Expect('temporary company results', 'inserted[Crm.OnBeforeInsert,Crm.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No 0 Yes Yes 74747 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '54');
        Observer.Expect('GetTable stored results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No 2 Yes Yes 74747 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '55');
        Observer.Expect('GetTable temporary results', 'inserted[Crm.OnBeforeInsert,Crm.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No 0 Yes Yes 74747 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Crm_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(6, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '54');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No No 0 No No 74747 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '54');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No No 0 No No 74747 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '54');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No No 0 No No 74747 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '54');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No No 0 No No 74747 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '54');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No No 0 No No 74747 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '54');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No No 0 No No 74747 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure User_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(7, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '52');
        Observer.Expect('constant results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000120 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '52');
        Observer.Expect('variable results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000120 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '53');
        Observer.Expect('temporary results', 'inserted[User.OnBeforeInsert,User.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000120 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '53');
        Observer.Expect('temporary company results', 'inserted[User.OnBeforeInsert,User.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000120 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '52');
        Observer.Expect('GetTable stored results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000120 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '53');
        Observer.Expect('GetTable temporary results', 'inserted[User.OnBeforeInsert,User.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000120 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure User_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(7, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '52');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000120 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '52');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000120 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '52');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000120 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '52');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000120 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '52');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000120 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '52');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000120 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Session_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(8, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '52');
        Observer.Expect('constant results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000110 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '52');
        Observer.Expect('variable results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000110 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '53');
        Observer.Expect('temporary results', 'inserted[Session.OnBeforeInsert,Session.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000110 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '53');
        Observer.Expect('temporary company results', 'inserted[Session.OnBeforeInsert,Session.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000110 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '52');
        Observer.Expect('GetTable stored results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000110 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '53');
        Observer.Expect('GetTable temporary results', 'inserted[Session.OnBeforeInsert,Session.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000110 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Session_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(8, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '52');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000110 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '52');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000110 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '52');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000110 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '52');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000110 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '52');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000110 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '52');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000110 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure AllObj_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(9, true, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '52');
        Observer.Expect('constant results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000038 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '52');
        Observer.Expect('variable results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000038 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '53');
#if BC28PLUS
        Observer.Expect('temporary results', 'inserted[AllObj.OnBeforeInsert,AllObj.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000038 Yes ');
#else
        Observer.Expect('temporary results', 'inserted[AllObj.OnBeforeInsert,AllObj.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No Yes Yes 2000000038 Yes ');
#endif
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '53');
#if BC28PLUS
        Observer.Expect('temporary company results', 'inserted[AllObj.OnBeforeInsert,AllObj.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000038 Yes ');
#else
        Observer.Expect('temporary company results', 'inserted[AllObj.OnBeforeInsert,AllObj.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No Yes Yes 2000000038 Yes ');
#endif
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '52');
        Observer.Expect('GetTable stored results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No No No 2000000038 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '53');
#if BC28PLUS
        Observer.Expect('GetTable temporary results', 'inserted[AllObj.OnBeforeInsert,AllObj.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes No Yes Yes 2000000038 Yes ');
#else
        Observer.Expect('GetTable temporary results', 'inserted[AllObj.OnBeforeInsert,AllObj.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes No Yes Yes 2000000038 Yes ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AllObj_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(9, false, Observer);
        Observer.Expect('constant raised', '<>');
        Observer.Expect('constant calls', '52');
        Observer.Expect('constant results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000038 No ');
        Observer.Expect('variable raised', '<>');
        Observer.Expect('variable calls', '52');
        Observer.Expect('variable results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000038 No ');
        Observer.Expect('temporary raised', '<>');
        Observer.Expect('temporary calls', '52');
        Observer.Expect('temporary results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000038 Yes ');
        Observer.Expect('temporary company raised', '<>');
        Observer.Expect('temporary company calls', '52');
        Observer.Expect('temporary company results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000038 Yes ');
        Observer.Expect('GetTable stored raised', '<>');
        Observer.Expect('GetTable stored calls', '52');
        Observer.Expect('GetTable stored results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000038 No ');
        Observer.Expect('GetTable temporary raised', '<>');
        Observer.Expect('GetTable temporary calls', '52');
        Observer.Expect('GetTable temporary results', 'Yes 0 No No No No No No No 0 0 No No No No No No 2000000038 Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Trig_Writes_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(1, false, Observer);
        Observer.Expect('Insert', '[Trig.OnBeforeInsert,Trig.trigger.OnInsert,Trig.OnAfterInsert]');
        Observer.Expect('Modify', '[Trig.OnBeforeModify,Trig.trigger.OnModify,Trig.OnAfterModify]');
        Observer.Expect('Validate', '[Trig.OnBeforeValidate,Trig.OnAfterValidate]');
        Observer.Expect('Rename', '[Trig.OnBeforeRename,Trig.trigger.OnRename,Trig.OnAfterRename]');
        Observer.Expect('Delete', '[Trig.OnBeforeDelete,Trig.trigger.OnDelete,Trig.OnAfterDelete]');
        Observer.Expect('Insert false', '[Trig.OnBeforeInsert,Trig.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Trig.OnBeforeDelete,Trig.trigger.OnDelete,Trig.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Trig_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(1, true, Observer);
        Observer.Expect('Insert', '[Trig.OnBeforeInsert,Trig.trigger.OnInsert,Trig.OnAfterInsert]');
        Observer.Expect('Modify', '[Trig.OnBeforeModify,Trig.trigger.OnModify,Trig.OnAfterModify]');
        Observer.Expect('Validate', '[Trig.OnBeforeValidate,Trig.OnAfterValidate]');
        Observer.Expect('Rename', '[Trig.OnBeforeRename,Trig.trigger.OnRename,Trig.OnAfterRename]');
        Observer.Expect('Delete', '[Trig.OnBeforeDelete,Trig.trigger.OnDelete,Trig.OnAfterDelete]');
        Observer.Expect('Insert false', '[Trig.OnBeforeInsert,Trig.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Trig.OnBeforeDelete,Trig.trigger.OnDelete,Trig.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Writes_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(2, false, Observer);
        Observer.Expect('Insert', '[Ext.OnBeforeInsert,Ext.trigger.OnBeforeInsert,Ext.trigger.OnAfterInsert,Ext.OnAfterInsert]');
        Observer.Expect('Modify', '[Ext.OnBeforeModify,Ext.trigger.OnBeforeModify,Ext.trigger.OnAfterModify,Ext.OnAfterModify]');
        Observer.Expect('Validate', '[Ext.OnBeforeValidate,Ext.trigger.OnAfterValidate,Ext.OnAfterValidate]');
        Observer.Expect('Rename', '[Ext.OnBeforeRename,Ext.trigger.OnBeforeRename,Ext.trigger.OnAfterRename,Ext.OnAfterRename]');
        Observer.Expect('Delete', '[Ext.OnBeforeDelete,Ext.trigger.OnBeforeDelete,Ext.trigger.OnAfterDelete,Ext.OnAfterDelete]');
        Observer.Expect('Insert false', '[Ext.OnBeforeInsert,Ext.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Ext.OnBeforeDelete,Ext.trigger.OnBeforeDelete,Ext.trigger.OnAfterDelete,Ext.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(2, true, Observer);
        Observer.Expect('Insert', '[Ext.OnBeforeInsert,Ext.trigger.OnBeforeInsert,Ext.trigger.OnAfterInsert,Ext.OnAfterInsert]');
        Observer.Expect('Modify', '[Ext.OnBeforeModify,Ext.trigger.OnBeforeModify,Ext.trigger.OnAfterModify,Ext.OnAfterModify]');
        Observer.Expect('Validate', '[Ext.OnBeforeValidate,Ext.trigger.OnAfterValidate,Ext.OnAfterValidate]');
        Observer.Expect('Rename', '[Ext.OnBeforeRename,Ext.trigger.OnBeforeRename,Ext.trigger.OnAfterRename,Ext.OnAfterRename]');
        Observer.Expect('Delete', '[Ext.OnBeforeDelete,Ext.trigger.OnBeforeDelete,Ext.trigger.OnAfterDelete,Ext.OnAfterDelete]');
        Observer.Expect('Insert false', '[Ext.OnBeforeInsert,Ext.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Ext.OnBeforeDelete,Ext.trigger.OnBeforeDelete,Ext.trigger.OnAfterDelete,Ext.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Dep_Writes_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(3, false, Observer);
        Observer.Expect('Insert', '[Dep.OnBeforeInsert,Dep.trigger.OnBeforeInsert,Dep.trigger.OnAfterInsert,Dep.OnAfterInsert]');
        Observer.Expect('Modify', '[Dep.OnBeforeModify,Dep.trigger.OnBeforeModify,Dep.trigger.OnAfterModify,Dep.OnAfterModify]');
        Observer.Expect('Validate', '[Dep.OnBeforeValidate,Dep.OnAfterValidate]');
        Observer.Expect('Rename', '[Dep.OnBeforeRename,Dep.trigger.OnBeforeRename,Dep.trigger.OnAfterRename,Dep.OnAfterRename]');
        Observer.Expect('Delete', '[Dep.OnBeforeDelete,Dep.trigger.OnBeforeDelete,Dep.trigger.OnAfterDelete,Dep.OnAfterDelete]');
        Observer.Expect('Insert false', '[Dep.OnBeforeInsert,Dep.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Dep.OnBeforeDelete,Dep.trigger.OnBeforeDelete,Dep.trigger.OnAfterDelete,Dep.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Dep_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(3, true, Observer);
        Observer.Expect('Insert', '[Dep.OnBeforeInsert,Dep.trigger.OnBeforeInsert,Dep.trigger.OnAfterInsert,Dep.OnAfterInsert]');
        Observer.Expect('Modify', '[Dep.OnBeforeModify,Dep.trigger.OnBeforeModify,Dep.trigger.OnAfterModify,Dep.OnAfterModify]');
        Observer.Expect('Validate', '[Dep.OnBeforeValidate,Dep.OnAfterValidate]');
        Observer.Expect('Rename', '[Dep.OnBeforeRename,Dep.trigger.OnBeforeRename,Dep.trigger.OnAfterRename,Dep.OnAfterRename]');
        Observer.Expect('Delete', '[Dep.OnBeforeDelete,Dep.trigger.OnBeforeDelete,Dep.trigger.OnAfterDelete,Dep.OnAfterDelete]');
        Observer.Expect('Insert false', '[Dep.OnBeforeInsert,Dep.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Dep.OnBeforeDelete,Dep.trigger.OnBeforeDelete,Dep.trigger.OnAfterDelete,Dep.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Writes_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(4, false, Observer);
        Observer.Expect('Insert', '[Flow.OnBeforeInsert,Flow.OnAfterInsert]');
        Observer.Expect('Modify', '[Flow.OnBeforeModify,Flow.OnAfterModify]');
        Observer.Expect('Validate', '[Flow.OnBeforeValidate,Flow.OnAfterValidate]');
        Observer.Expect('Rename', '[Flow.OnBeforeRename,Flow.OnAfterRename]');
        Observer.Expect('Delete', '[Flow.OnBeforeDelete,Flow.OnAfterDelete]');
        Observer.Expect('Insert false', '[Flow.OnBeforeInsert,Flow.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Flow.OnBeforeDelete,Flow.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(4, true, Observer);
        Observer.Expect('Insert', '[Flow.OnBeforeInsert,Flow.OnAfterInsert]');
        Observer.Expect('Modify', '[Flow.OnBeforeModify,Flow.OnAfterModify]');
        Observer.Expect('Validate', '[Flow.OnBeforeValidate,Flow.OnAfterValidate]');
        Observer.Expect('Rename', '[Flow.OnBeforeRename,Flow.OnAfterRename]');
        Observer.Expect('Delete', '[Flow.OnBeforeDelete,Flow.OnAfterDelete]');
        Observer.Expect('Insert false', '[Flow.OnBeforeInsert,Flow.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Flow.OnBeforeDelete,Flow.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure TempType_Writes_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(5, false, Observer);
        Observer.Expect('Insert', '[TempType.OnBeforeInsert,TempType.OnAfterInsert]');
        Observer.Expect('Modify', '[TempType.OnBeforeModify,TempType.OnAfterModify]');
        Observer.Expect('Validate', '[TempType.OnBeforeValidate,TempType.OnAfterValidate]');
        Observer.Expect('Rename', '[TempType.OnBeforeRename,TempType.OnAfterRename]');
        Observer.Expect('Delete', '[TempType.OnBeforeDelete,TempType.OnAfterDelete]');
        Observer.Expect('Insert false', '[TempType.OnBeforeInsert,TempType.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[TempType.OnBeforeDelete,TempType.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure TempType_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(5, true, Observer);
        Observer.Expect('Insert', '[TempType.OnBeforeInsert,TempType.OnAfterInsert]');
        Observer.Expect('Modify', '[TempType.OnBeforeModify,TempType.OnAfterModify]');
        Observer.Expect('Validate', '[TempType.OnBeforeValidate,TempType.OnAfterValidate]');
        Observer.Expect('Rename', '[TempType.OnBeforeRename,TempType.OnAfterRename]');
        Observer.Expect('Delete', '[TempType.OnBeforeDelete,TempType.OnAfterDelete]');
        Observer.Expect('Insert false', '[TempType.OnBeforeInsert,TempType.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[TempType.OnBeforeDelete,TempType.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Crm_Writes_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(6, false, Observer);
        Observer.Expect('Insert', '[Crm.OnBeforeInsert,Crm.OnAfterInsert]');
        Observer.Expect('Modify', '[Crm.OnBeforeModify,Crm.OnAfterModify]');
        Observer.Expect('Validate', '[Crm.OnBeforeValidate,Crm.OnAfterValidate]');
        Observer.Expect('Delete', '[Crm.OnBeforeDelete,Crm.OnAfterDelete]');
        Observer.Expect('Insert false', '[Crm.OnBeforeInsert,Crm.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Crm.OnBeforeDelete,Crm.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Crm_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(6, true, Observer);
        Observer.Expect('Insert', '[Crm.OnBeforeInsert,Crm.OnAfterInsert]');
        Observer.Expect('Modify', '[Crm.OnBeforeModify,Crm.OnAfterModify]');
        Observer.Expect('Validate', '[Crm.OnBeforeValidate,Crm.OnAfterValidate]');
        Observer.Expect('Delete', '[Crm.OnBeforeDelete,Crm.OnAfterDelete]');
        Observer.Expect('Insert false', '[Crm.OnBeforeInsert,Crm.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Crm.OnBeforeDelete,Crm.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure User_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(7, true, Observer);
        Observer.Expect('Insert', '[User.OnBeforeInsert,User.OnAfterInsert]');
        Observer.Expect('Modify', '[User.OnBeforeModify,User.OnAfterModify]');
        Observer.Expect('Validate', '[User.OnBeforeValidate,User.OnAfterValidate]');
        Observer.Expect('Delete', '[User.OnBeforeDelete,User.OnAfterDelete]');
        Observer.Expect('Insert false', '[User.OnBeforeInsert,User.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[User.OnBeforeDelete,User.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure Session_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(8, true, Observer);
        Observer.Expect('Insert', '[Session.OnBeforeInsert,Session.OnAfterInsert]');
        Observer.Expect('Modify', '[Session.OnBeforeModify,Session.OnAfterModify]');
        Observer.Expect('Validate', '[Session.OnBeforeValidate,Session.OnAfterValidate]');
        Observer.Expect('Delete', '[Session.OnBeforeDelete,Session.OnAfterDelete]');
        Observer.Expect('Insert false', '[Session.OnBeforeInsert,Session.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[Session.OnBeforeDelete,Session.OnAfterDelete]');
        Observer.Verify();
    end;

    [Test]
    procedure AllObj_TemporaryWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Writes(9, true, Observer);
        Observer.Expect('Insert', '[AllObj.OnBeforeInsert,AllObj.OnAfterInsert]');
        Observer.Expect('Modify', '[AllObj.OnBeforeModify,AllObj.OnAfterModify]');
        Observer.Expect('Validate', '[AllObj.OnBeforeValidate,AllObj.OnAfterValidate]');
        Observer.Expect('Delete', '[AllObj.OnBeforeDelete,AllObj.OnAfterDelete]');
        Observer.Expect('Insert false', '[AllObj.OnBeforeInsert,AllObj.OnAfterInsert]');
        Observer.Expect('DeleteAll', '[AllObj.OnBeforeDelete,AllObj.OnAfterDelete]');
        Observer.Verify();
    end;
}
