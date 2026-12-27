// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (69160); TiReadEventObjects.al (codeunit 73603: subscribers to the ten table events of Company, in-memory log codeunit 73607)
// Probe (al-runner issue 8238): which table events of the platform table Company a read raises (install code that counts or picks companies).
//   Each statement runs alone and the test observes the names of the events it raised ([] = no table event). Company data (count, names) is
//   not observed. The control validates "Display Name" with its own value (no write).
// BC result (measured on BC 28.5 and 27.5): no read of Company raises a table event (IsEmpty, Count, FindFirst, Get, FindSet with Next,
//   SetRange + Count, Reset, a field read, RecordRef IsEmpty/Count). The control: Validate "Display Name" raises OnBeforeValidate then
//   OnAfterValidate; Insert, Modify, Rename and Delete of a temporary Company record raise their OnBefore/OnAfter pair.
//   Side finding (first version of this probe): install code raises the Company OnBeforeInsertEvent inside OnInstallAppPerCompany, so a
//   Company subscriber that writes to the database breaks the app install (the subscribers here log in memory).
// Added later: the other reads of a Company Record (FindLast, Find, Next(-1), FindSet(true), GetBySystemId, views, filters,
//   SetLoadFields, LockTable, Copy, Init, field assignment), and the reads of the row tests through a RecordRef on Company,
//   opened by constant number, number from a variable, company name, ChangeCompany (current company only) and GetTable.
// BC result (measured on BC 27.5, 28.5 and 29.0, the same on each): none of them raises a table event of Company. The control
//   on a temporary RecordRef: Insert, Modify, FieldRef.Validate, Rename, Delete and DeleteAll raise their events; a
//   FieldRef.Value assignment raises none.
// BC versions: 27 - 29
codeunit 73605 "LT TI Company Read Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Raised: Text;
        Results: Text;
        Calls: Integer;

    local procedure Take(): Text
    var
        Log: Codeunit "LT TI Company Event Log";
    begin
        exit(Log.Take());
    end;

    [Test]
    procedure Company_Reads_RaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        RecRef: RecordRef;
        Name: Text;
        Found: Boolean;
        N: Integer;
    begin
        Take();
        Found := Company.IsEmpty();
        Observer.Observe('IsEmpty', Take());
        N := Company.Count();
        Observer.Observe('Count', Take());
        Found := Company.FindFirst();
        Observer.Observe('FindFirst', Take());
        Observer.Observe('Get CompanyName', Format(Company.Get(CompanyName())) + ' ' + Take());
        if Company.FindSet() then
            repeat
                N += 1;
            until Company.Next() = 0;
        Observer.Observe('FindSet Next', Take());
        Company.SetRange(Name, CompanyName());
        Observer.Observe('SetRange Count', Format(Company.Count()) + ' ' + Take());
        Company.Reset();
        Observer.Observe('Reset', Take());
        Company.Get(CompanyName());
        Name := Company."Display Name";
        Observer.Observe('field read', Take());
        RecRef.Open(Database::Company);
        Found := RecRef.IsEmpty();
        N := RecRef.Count();
        Observer.Observe('RecordRef IsEmpty Count', Take());
        RecRef.Close();
        Observer.Expect('IsEmpty', '[]');
        Observer.Expect('Count', '[]');
        Observer.Expect('FindFirst', '[]');
        Observer.Expect('Get CompanyName', 'Yes []');
        Observer.Expect('FindSet Next', '[]');
        Observer.Expect('SetRange Count', '1 []');
        Observer.Expect('Reset', '[]');
        Observer.Expect('field read', '[]');
        Observer.Expect('RecordRef IsEmpty Count', '[]');
        Observer.Verify();
    end;

    // The control: the Company subscribers are bound (Validate raises its events without a write).
    [Test]
    procedure Company_ValidateSameValue_RaisesValidateEvents()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
    begin
        Take();
        Company.Get(CompanyName());
        Company.Validate("Display Name", Company."Display Name");
        Observer.Observe('Validate Display Name', Take());
        Observer.Expect('Validate Display Name', '[Company.OnBeforeValidate,Company.OnAfterValidate]');
        Observer.Verify();
    end;

    // The control on a temporary Company record: writes raise the table events without touching the database.
    [Test]
    procedure Company_TemporaryRecordWrites_RaiseTheirEvents()
    var
        Observer: Codeunit "Probe Observer";
        TempCompany: Record Company temporary;
    begin
        Take();
        TempCompany.Init();
        TempCompany.Name := 'LT TI TEMP';
        TempCompany.Insert();
        Observer.Observe('temp Insert', Take());
        TempCompany."Display Name" := 'Temp';
        TempCompany.Modify();
        Observer.Observe('temp Modify', Take());
        TempCompany.Rename('LT TI TEMP2');
        Observer.Observe('temp Rename', Take());
        TempCompany.Delete();
        Observer.Observe('temp Delete', Take());
        Observer.Expect('temp Insert', '[Company.OnBeforeInsert,Company.OnAfterInsert]');
        Observer.Expect('temp Modify', '[Company.OnBeforeModify,Company.OnAfterModify]');
        Observer.Expect('temp Rename', '[Company.OnBeforeRename,Company.OnAfterRename]');
        Observer.Expect('temp Delete', '[Company.OnBeforeDelete,Company.OnAfterDelete]');
        Observer.Verify();
    end;

    local procedure RefSetup()
    begin
        Clear(Raised);
        Clear(Results);
        Clear(Calls);
        Take();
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

    [Test]
    procedure Company_MoreRecordReads_RaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        Other: Record Company;
        Rid: RecordId;
        T: Text;
        N: Integer;
    begin
        RefSetup();
        Keep(Format(Company.FindLast()));
        Mark('FindLast');
        Keep(Format(Company.Find('-')));
        Mark('Find -');
        Keep(Format(Company.Find('+')));
        Mark('Find +');
        Keep(Format(Company.Find('=')));
        Mark('Find =');
        N := Company.Next(-1);
        Mark('Next -1');
        N := Company.CountApprox();
        Mark('CountApprox');
        Keep(Format(Company.FindSet(true)));
        Mark('FindSet true');
        Company.Get(CompanyName());
        Keep(Format(Other.GetBySystemId(Company.SystemId)));
        Mark('Get GetBySystemId');
        Rid := Company.RecordId();
        Mark('RecordId');
        Company.SetFilter(Name, '%1', CompanyName());
        Mark('SetFilter');
        T := Company.GetView();
        Mark('GetView');
        Company.SetView(T);
        Mark('SetView');
        Keep(Format(Company.HasFilter()));
        Mark('HasFilter');
        T := Company.GetFilters();
        Mark('GetFilters');
        Company.SetRecFilter();
        Mark('SetRecFilter');
        Company.SetCurrentKey(Name);
        Mark('SetCurrentKey');
        Company.SetLoadFields("Display Name");
        Mark('SetLoadFields');
        Company.LockTable();
        Mark('LockTable');
        Keep(Format(Company.FindLast()));
        Mark('FindLast after LockTable');
        Company.SetPermissionFilter();
        Mark('SetPermissionFilter');
        Other.Copy(Company);
        Mark('Copy');
        Company.Init();
        Mark('Init');
        Company."Display Name" := 'Assigned';
        Mark('field assign');
        Observer.Observe('raised', '<' + Raised + '>');
        Observer.Observe('calls', Format(Calls));
        Observer.Observe('results', Results);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '23');
        Observer.Expect('results', 'Yes Yes Yes Yes Yes Yes Yes Yes ');
        Observer.Verify();
    end;

    local procedure ReadCalls(var RecRef: RecordRef)
    var
        Company: Record Company;
        Dup: RecordRef;
        FldRef: FieldRef;
        Rid: RecordId;
        SysId: Guid;
        V: Variant;
        T: Text;
        N: Integer;
    begin
        Company.Get(CompanyName());
        SysId := Company.SystemId;
        Rid := Company.RecordId();
        Take();

        Keep(Format(RecRef.IsEmpty()));
        Mark('IsEmpty');
        N := RecRef.Count();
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
        N := RecRef.Next();
        Mark('Next');
        N := RecRef.Next(-1);
        Mark('Next -1');
        Keep(Format(RecRef.FindSet(true)));
        Mark('FindSet true');
        Keep(Format(RecRef.GetBySystemId(SysId)));
        Mark('GetBySystemId');
        Keep(Format(RecRef.Get(Rid)));
        Mark('Get RecordId');
        RecRef.SetView('SORTING(Name) WHERE(Name=FILTER(*))');
        Mark('SetView');
        T := RecRef.GetView();
        Mark('GetView');
        Keep(Format(RecRef.HasFilter()));
        Mark('HasFilter');
        T := RecRef.GetFilters();
        Mark('GetFilters');
        RecRef.SetRecFilter();
        Mark('SetRecFilter');
        FldRef := RecRef.Field(Company.FieldNo("Display Name"));
        Mark('Field');
        FldRef := RecRef.FieldIndex(1);
        Mark('FieldIndex');
        V := FldRef.Value();
        Mark('FieldRef.Value read');
        FldRef := RecRef.Field(Company.FieldNo(Name));
        FldRef.SetRange(CompanyName());
        Mark('FieldRef.SetRange 1');
        FldRef.SetRange(CompanyName(), CompanyName());
        Mark('FieldRef.SetRange 2');
        FldRef.SetRange();
        Mark('FieldRef.SetRange 0');
        FldRef.SetFilter('*');
        Mark('FieldRef.SetFilter 1');
        FldRef.SetFilter('%1', CompanyName());
        Mark('FieldRef.SetFilter one value');
        FldRef.SetFilter('%1|%2', CompanyName(), 'Z');
        Mark('FieldRef.SetFilter two values');
        T := FldRef.GetFilter();
        Mark('FieldRef.GetFilter');
        Keep(Format(FldRef.Relation()));
        Mark('FieldRef.Relation');
        T := Format(FldRef.Name()) + Format(FldRef.Number()) + Format(FldRef.Type()) + Format(FldRef.Length());
        Mark('FieldRef.Name Number Type Length');
        RecRef.SetLoadFields(Company.FieldNo("Display Name"));
        Mark('SetLoadFields');
        RecRef.AddLoadFields(Company.FieldNo(Name));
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
        T := Format(RecRef.Number()) + RecRef.Name + Format(RecRef.IsTemporary()) + RecRef.Caption + Format(RecRef.FieldCount()) + Format(RecRef.FieldExist(1)) + Format(RecRef.CurrentKeyIndex());
        Mark('Number Name Caption IsTemporary FieldCount FieldExist CurrentKeyIndex');
        N := RecRef.KeyIndex(1).FieldCount();
        Mark('KeyIndex');
        Dup := RecRef.Duplicate();
        Mark('Duplicate');
        Dup := RecRef;
        Mark('assign RecordRef');
        RecRef.SetTable(Company);
        Mark('SetTable');
        RecRef.Reset();
        Mark('Reset');
        RecRef.Init();
        Mark('Init');
        FldRef := RecRef.Field(Company.FieldNo("Display Name"));
        FldRef.Value := 'Assigned';
        Mark('FieldRef.Value write Text');
        V := 'Variant';
        FldRef.Value := V;
        Mark('FieldRef.Value write Variant');
        FldRef := RecRef.Field(Company.FieldNo(Name));
        FldRef.Value := 'LT TI NONE';
        Mark('FieldRef.Value write Name');
        RecRef.Close();
        Mark('Close');
    end;

    local procedure ExpectReads(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('raised', '<' + Raised + '>');
        Observer.Observe('calls', Format(Calls));
        Observer.Observe('results', Results);
    end;

    [Test]
    procedure Company_RecordRefOpenConstant_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        RefSetup();
        RecRef.Open(Database::Company);
        Mark('Open');
        ReadCalls(RecRef);
        ExpectReads(Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '53');
        Observer.Expect('results', 'No Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes 0 Yes Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Company_RecordRefOpenVariable_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        TableNo: Integer;
    begin
        RefSetup();
        TableNo := Database::Company;
        RecRef.Open(TableNo);
        Mark('Open variable');
        ReadCalls(RecRef);
        ExpectReads(Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '53');
        Observer.Expect('results', 'No Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes 0 Yes Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Company_RecordRefOpenCompany_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        RefSetup();
        RecRef.Open(Database::Company, false, CompanyName());
        Mark('Open company name');
        ReadCalls(RecRef);
        ExpectReads(Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '53');
        Observer.Expect('results', 'No Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes 0 Yes Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Company_RecordRefChangeCompany_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        RefSetup();
        RecRef.Open(Database::Company);
        Mark('Open');
        Keep(Format(RecRef.ChangeCompany(CompanyName())));
        Mark('ChangeCompany');
        ReadCalls(RecRef);
        ExpectReads(Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '54');
        Observer.Expect('results', 'Yes No Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes 0 Yes Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Company_RecordRefGetTable_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        RecRef: RecordRef;
    begin
        RefSetup();
        Company.Get(CompanyName());
        Take();
        RecRef.GetTable(Company);
        Mark('GetTable');
        ReadCalls(RecRef);
        ExpectReads(Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '53');
        Observer.Expect('results', 'No Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes Yes 0 Yes Yes ');
        Observer.Verify();
    end;

    // The control: writes through a temporary reference to Company raise the table events without touching the database.
    [Test]
    procedure Company_TemporaryRecordRefWrites_RaiseTheirEvents()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RefSetup();
        RecRef.Open(Database::Company, true);
        FldRef := RecRef.Field(Company.FieldNo(Name));
        FldRef.Value := 'LT TI TEMP';
        RecRef.Insert();
        Observer.Observe('temp Insert', Take());
        FldRef := RecRef.Field(Company.FieldNo("Display Name"));
        FldRef.Value := 'Temp';
        Observer.Observe('temp assign', Take());
        RecRef.Modify();
        Observer.Observe('temp Modify', Take());
        FldRef.Validate('Temp 2');
        Observer.Observe('temp Validate', Take());
        RecRef.Rename('LT TI TEMP2');
        Observer.Observe('temp Rename', Take());
        RecRef.Delete(true);
        Observer.Observe('temp Delete', Take());
        RecRef.Insert();
        Take();
        RecRef.DeleteAll();
        Observer.Observe('temp DeleteAll', Take());
        Observer.Expect('temp Insert', '[Company.OnBeforeInsert,Company.OnAfterInsert]');
        Observer.Expect('temp assign', '[]');
        Observer.Expect('temp Modify', '[Company.OnBeforeModify,Company.OnAfterModify]');
        Observer.Expect('temp Validate', '[Company.OnBeforeValidate,Company.OnAfterValidate]');
        Observer.Expect('temp Rename', '[Company.OnBeforeRename,Company.OnAfterRename]');
        Observer.Expect('temp Delete', '[Company.OnBeforeDelete,Company.OnAfterDelete]');
        Observer.Expect('temp DeleteAll', '[Company.OnBeforeDelete,Company.OnAfterDelete]');
        Observer.Verify();
    end;
}
