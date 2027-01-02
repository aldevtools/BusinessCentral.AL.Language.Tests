// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (69160); TiReadEventObjects.al (table 73600 with subscribers to its ten table events, in-memory log codeunit 73601)
// Probe (al-runner issue 8238): which table events a read of a record raises. Each test fills three rows, empties the log, runs one statement
//   at a time and observes the names of the events the statement raised ([] = no table event).
// BC result (measured on BC 28.5 and 27.5): no read raises a table event: IsEmpty, Get (found and missing), Find('-'/'+'/'='), FindFirst,
//   FindLast, FindSet/FindSet(true) with Next, Next(-1), Count, CountApprox, SetRange, SetFilter, Reset, SetCurrentKey, SetAscending, a field
//   read, a field assignment without Validate, Init, Copy, TransferFields, SetLoadFields + Get, LockTable + FindLast, GetFilters/HasFilter, and
//   RecordRef Open/IsEmpty/FindFirst/Next/Count/FieldRef read/FieldRef SetRange/Close; also not on an empty table. The control: Insert,
//   Modify, Delete (false and true), Rename and Validate of the subscribed field raise their OnBefore/OnAfter pair; Validate of another field
//   raises none; ModifyAll and DeleteAll raise the pair once per row, for RunTrigger false as well as true (the table has subscribers).
// Added later (reads through a RecordRef, TiReadEventRowExt.al: table extension 73608 with a FlowField and a related field):
//   one test per way of opening (constant number, number from a variable, company name, ChangeCompany, GetTable, temporary),
//   with one stored row and with none. Each test runs about 56 calls, empties the log after every call and collects the calls
//   that raised an event ('<>' = none). 'calls' is the number of calls counted, 'results' their return values in call order.
// BC result (measured on BC 27.5, 28.5 and 29.0, the same on each): no call raises a table event, including FieldRef.Value
//   assignment without Modify. The control: Insert, Modify, Delete, Rename and DeleteAll through a RecordRef (with and without
//   RunTrigger) and FieldRef.Validate of the subscribed field raise their OnBefore/OnAfter pair, and so does Insert through
//   each way of opening. RecordRef has no ModifyAll. ChangeCompany was measured with the current company only.
// BC versions: 27 - 29
codeunit 73604 "LT TI Read Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Raised: Text;
        Results: Text;
        Calls: Integer;
        StoredSystemId: Guid;

    local procedure Setup()
    var
        Row: Record "LT TI Read Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Code := 'A';
        Row.Description := 'Alpha';
        Row.Amount := 1;
        Row.Insert();
        Row.Code := 'B';
        Row.Description := 'Beta';
        Row.Amount := 2;
        Row.Insert();
        Row.Code := 'C';
        Row.Description := 'Gamma';
        Row.Amount := 3;
        Row.Insert();
        Take();
    end;

    local procedure Take(): Text
    var
        Log: Codeunit "LT TI Row Event Log";
    begin
        exit(Log.Take());
    end;

    [Test]
    procedure Find_Family_RaisesNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TI Read Row";
        N: Integer;
    begin
        Setup();
        Observer.Observe('IsEmpty', Format(Row.IsEmpty()) + ' ' + Take());
        Observer.Observe('Get found', Format(Row.Get('B')) + ' ' + Take());
        Observer.Observe('Get missing', Format(Row.Get('Z')) + ' ' + Take());
        Observer.Observe('Find -', Format(Row.Find('-')) + ' ' + Take());
        Observer.Observe('Find +', Format(Row.Find('+')) + ' ' + Take());
        Observer.Observe('Find =', Format(Row.Find('=')) + ' ' + Take());
        Observer.Observe('FindFirst', Format(Row.FindFirst()) + ' ' + Take());
        Observer.Observe('FindLast', Format(Row.FindLast()) + ' ' + Take());
        N := 0;
        if Row.FindSet() then
            repeat
                N += 1;
            until Row.Next() = 0;
        Observer.Observe('FindSet Next', Format(N) + ' ' + Take());
        N := 0;
        if Row.FindSet(true) then
            repeat
                N += 1;
            until Row.Next() = 0;
        Observer.Observe('FindSet ForUpdate Next', Format(N) + ' ' + Take());
        Observer.Observe('Next -1', Format(Row.Next(-1)) + ' ' + Take());
        Observer.Observe('Count', Format(Row.Count()) + ' ' + Take());
        N := Row.CountApprox();
        Observer.Observe('CountApprox', Take());
        Observer.Expect('IsEmpty', 'No []');
        Observer.Expect('Get found', 'Yes []');
        Observer.Expect('Get missing', 'No []');
        Observer.Expect('Find -', 'Yes []');
        Observer.Expect('Find +', 'Yes []');
        Observer.Expect('Find =', 'Yes []');
        Observer.Expect('FindFirst', 'Yes []');
        Observer.Expect('FindLast', 'Yes []');
        Observer.Expect('FindSet Next', '3 []');
        Observer.Expect('FindSet ForUpdate Next', '3 []');
        Observer.Expect('Next -1', '-1 []');
        Observer.Expect('Count', '3 []');
        Observer.Expect('CountApprox', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure Find_EmptyTable_RaisesNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TI Read Row";
    begin
        Setup();
        Row.DeleteAll();
        Observer.Observe('DeleteAll false on three rows', Take());
        Observer.Observe('IsEmpty', Format(Row.IsEmpty()) + ' ' + Take());
        Observer.Observe('FindFirst', Format(Row.FindFirst()) + ' ' + Take());
        Observer.Observe('FindSet', Format(Row.FindSet()) + ' ' + Take());
        Observer.Observe('Count', Format(Row.Count()) + ' ' + Take());
        Observer.Expect('DeleteAll false on three rows', '[Row.OnBeforeDelete,Row.OnAfterDelete,Row.OnBeforeDelete,Row.OnAfterDelete,Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('IsEmpty', 'Yes []');
        Observer.Expect('FindFirst', 'No []');
        Observer.Expect('FindSet', 'No []');
        Observer.Expect('Count', '0 []');
        Observer.Verify();
    end;

    [Test]
    procedure Filters_Keys_Fields_RaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TI Read Row";
        Other: Record "LT TI Read Row";
        Desc: Text;
        Amt: Decimal;
    begin
        Setup();
        Row.SetRange(Code, 'A', 'B');
        Observer.Observe('SetRange', Take());
        Row.SetFilter(Description, '%1|%2', 'Alpha', 'Gamma');
        Observer.Observe('SetFilter', Take());
        Observer.Observe('Count filtered', Format(Row.Count()) + ' ' + Take());
        Row.Reset();
        Observer.Observe('Reset', Take());
        Row.SetCurrentKey(Description);
        Observer.Observe('SetCurrentKey', Take());
        Row.SetAscending(Description, false);
        Observer.Observe('SetAscending', Take());
        Observer.Observe('FindFirst by key', Format(Row.FindFirst()) + ' ' + Row.Code + ' ' + Take());
        Desc := Row.Description;
        Amt := Row.Amount;
        Observer.Observe('field read', Desc + ' ' + Format(Amt) + ' ' + Take());
        Row.Description := 'Changed';
        Observer.Observe('field assign without Validate', Take());
        Row.Init();
        Observer.Observe('Init', Take());
        Other.Copy(Row);
        Observer.Observe('Copy', Take());
        Other.TransferFields(Row);
        Observer.Observe('TransferFields', Take());
        Row.SetLoadFields(Description);
        Observer.Observe('SetLoadFields Get', Format(Row.Get('C')) + ' ' + Take());
        Row.LockTable();
        Observer.Observe('LockTable FindLast', Format(Row.FindLast()) + ' ' + Take());
        Observer.Observe('GetFilters HasFilter', Row.GetFilters() + ' ' + Format(Row.HasFilter()) + ' ' + Take());
        Observer.Expect('SetRange', '[]');
        Observer.Expect('SetFilter', '[]');
        Observer.Expect('Count filtered', '1 []');
        Observer.Expect('Reset', '[]');
        Observer.Expect('SetCurrentKey', '[]');
        Observer.Expect('SetAscending', '[]');
        Observer.Expect('FindFirst by key', 'Yes C []');
        Observer.Expect('field read', 'Gamma 3 []');
        Observer.Expect('field assign without Validate', '[]');
        Observer.Expect('Init', '[]');
        Observer.Expect('Copy', '[]');
        Observer.Expect('TransferFields', '[]');
        Observer.Expect('SetLoadFields Get', 'Yes []');
        Observer.Expect('LockTable FindLast', 'Yes []');
        Observer.Expect('GetFilters HasFilter', ' No []');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Reads_RaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Setup();
        RecRef.Open(Database::"LT TI Read Row");
        Observer.Observe('Open', Take());
        Observer.Observe('IsEmpty', Format(RecRef.IsEmpty()) + ' ' + Take());
        Observer.Observe('FindFirst', Format(RecRef.FindFirst()) + ' ' + Take());
        Observer.Observe('Next', Format(RecRef.Next()) + ' ' + Take());
        Observer.Observe('Count', Format(RecRef.Count()) + ' ' + Take());
        FldRef := RecRef.Field(2);
        Observer.Observe('FieldRef read', Format(FldRef.Value()) + ' ' + Take());
        FldRef.SetRange('Gamma');
        Observer.Observe('FieldRef SetRange FindFirst', Format(RecRef.FindFirst()) + ' ' + Take());
        RecRef.Close();
        Observer.Observe('Close', Take());
        Observer.Expect('Open', '[]');
        Observer.Expect('IsEmpty', 'No []');
        Observer.Expect('FindFirst', 'Yes []');
        Observer.Expect('Next', '1 []');
        Observer.Expect('Count', '3 []');
        Observer.Expect('FieldRef read', 'Beta []');
        Observer.Expect('FieldRef SetRange FindFirst', 'Yes []');
        Observer.Expect('Close', '[]');
        Observer.Verify();
    end;

    // The control: the subscribers are bound, and which events each write raises.
    [Test]
    procedure Writes_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TI Read Row";
    begin
        Setup();
        Row.Init();
        Row.Code := 'D';
        Row.Insert(false);
        Observer.Observe('Insert false', Take());
        Row.Code := 'E';
        Row.Insert(true);
        Observer.Observe('Insert true', Take());
        Row.Get('A');
        Row.Amount := 10;
        Row.Modify(false);
        Observer.Observe('Modify false', Take());
        Row.Modify(true);
        Observer.Observe('Modify true', Take());
        Row.Validate(Description, 'Validated');
        Observer.Observe('Validate', Take());
        Row.Validate(Amount, 11);
        Observer.Observe('Validate other field', Take());
        Row.Rename('F');
        Observer.Observe('Rename', Take());
        Row.Delete(false);
        Observer.Observe('Delete false', Take());
        Row.Get('B');
        Row.Delete(true);
        Observer.Observe('Delete true', Take());
        Row.Reset();
        Row.ModifyAll(Amount, 5, false);
        Observer.Observe('ModifyAll false', Take());
        Row.ModifyAll(Amount, 6, true);
        Observer.Observe('ModifyAll true', Take());
        Row.SetRange(Code, 'C');
        Row.DeleteAll(false);
        Observer.Observe('DeleteAll false one row', Take());
        Row.SetRange(Code);
        Row.DeleteAll(true);
        Observer.Observe('DeleteAll true', Take());
        Observer.Expect('Insert false', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('Insert true', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('Modify false', '[Row.OnBeforeModify,Row.OnAfterModify]');
        Observer.Expect('Modify true', '[Row.OnBeforeModify,Row.OnAfterModify]');
        Observer.Expect('Validate', '[Row.OnBeforeValidate,Row.OnAfterValidate]');
        Observer.Expect('Validate other field', '[]');
        Observer.Expect('Rename', '[Row.OnBeforeRename,Row.OnAfterRename]');
        Observer.Expect('Delete false', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('Delete true', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('ModifyAll false', '[Row.OnBeforeModify,Row.OnAfterModify,Row.OnBeforeModify,Row.OnAfterModify,Row.OnBeforeModify,Row.OnAfterModify]');
        Observer.Expect('ModifyAll true', '[Row.OnBeforeModify,Row.OnAfterModify,Row.OnBeforeModify,Row.OnAfterModify,Row.OnBeforeModify,Row.OnAfterModify]');
        Observer.Expect('DeleteAll false one row', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('DeleteAll true', '[Row.OnBeforeDelete,Row.OnAfterDelete,Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Verify();
    end;

    // One row (Code B) or none; empties the log and the counters.
    local procedure RefSetup(OneRow: Boolean)
    var
        Row: Record "LT TI Read Row";
    begin
        Row.DeleteAll();
        StoredSystemId := CreateGuid();
        if OneRow then begin
            Row.Init();
            Row.Code := 'B';
            Row.Description := 'Beta';
            Row.Amount := 2;
            Row.Insert();
            StoredSystemId := Row.SystemId;
        end;
        Clear(Raised);
        Clear(Results);
        Clear(Calls);
        Take();
    end;

    // Counts one call: adds its name and events to Raised when it raised any.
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

    local procedure ReadCalls(var RecRef: RecordRef)
    var
        Row: Record "LT TI Read Row";
        Dup: RecordRef;
        FldRef: FieldRef;
        Rid: RecordId;
        V: Variant;
        T: Text;
        N: Integer;
    begin
        Row.Code := 'B';
        Rid := Row.RecordId();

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
        Keep(Format(RecRef.Get(Rid)));
        Mark('Get RecordId');
        RecRef.SetView('SORTING(Code) WHERE(Code=FILTER(A..C))');
        Mark('SetView');
        T := RecRef.GetView();
        Mark('GetView');
        Keep(Format(RecRef.HasFilter()));
        Mark('HasFilter');
        Keep(RecRef.GetFilters());
        Mark('GetFilters');
        RecRef.SetRecFilter();
        Mark('SetRecFilter');
        FldRef := RecRef.Field(2);
        Mark('Field');
        FldRef := RecRef.FieldIndex(2);
        Mark('FieldIndex');
        V := FldRef.Value();
        Mark('FieldRef.Value read');
        FldRef := RecRef.Field(2);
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
        FldRef := RecRef.Field(73608);
        FldRef.CalcField();
        Keep(Format(FldRef.Value()));
        Mark('FieldRef.CalcField');
        FldRef := RecRef.Field(3);
        FldRef.CalcSum();
        Mark('FieldRef.CalcSum');
        FldRef := RecRef.Field(73609);
        Keep(Format(FldRef.Relation()));
        Mark('FieldRef.Relation');
        T := Format(FldRef.Name()) + Format(FldRef.Number()) + Format(FldRef.Type()) + Format(FldRef.Length());
        Mark('FieldRef.Name Number Type Length');
        RecRef.SetLoadFields(2);
        Mark('SetLoadFields');
        RecRef.AddLoadFields(3);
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
        Keep(Format(RecRef.Number()) + RecRef.Name + Format(RecRef.IsTemporary()));
        T := RecRef.Caption + Format(RecRef.FieldCount()) + Format(RecRef.FieldExist(2)) + Format(RecRef.CurrentKeyIndex());
        Mark('Number Name Caption IsTemporary FieldCount FieldExist CurrentKeyIndex');
        N := RecRef.KeyIndex(1).FieldCount();
        Mark('KeyIndex');
        Dup := RecRef.Duplicate();
        Mark('Duplicate');
        Dup := RecRef;
        Mark('assign RecordRef');
        RecRef.SetTable(Row);
        Mark('SetTable');
        RecRef.Reset();
        Mark('Reset');
        RecRef.Init();
        Mark('Init');
        FldRef := RecRef.Field(2);
        FldRef.Value := 'Assigned';
        Mark('FieldRef.Value write Text');
        FldRef := RecRef.Field(1);
        FldRef.Value := 'Z';
        Mark('FieldRef.Value write Code');
        FldRef := RecRef.Field(3);
        FldRef.Value := 7;
        Mark('FieldRef.Value write Decimal');
        V := 'Variant';
        FldRef := RecRef.Field(2);
        FldRef.Value := V;
        Mark('FieldRef.Value write Variant');
        RecRef.Close();
        Mark('Close');
    end;

    local procedure ExpectReads(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('raised', '<' + Raised + '>');
        Observer.Observe('calls', Format(Calls));
        Observer.Observe('results', Results);
    end;

    local procedure RunConstant(OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
    begin
        RefSetup(OneRow);
        RecRef.Open(Database::"LT TI Read Row");
        Mark('Open');
        ReadCalls(RecRef);
        ExpectReads(Observer);
    end;

    local procedure RunVariable(OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        TableNo: Integer;
    begin
        RefSetup(OneRow);
        TableNo := Database::"LT TI Read Row";
        RecRef.Open(TableNo);
        Mark('Open variable');
        ReadCalls(RecRef);
        ExpectReads(Observer);
    end;

    local procedure RunCompanyName(OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
    begin
        RefSetup(OneRow);
        RecRef.Open(Database::"LT TI Read Row", false, CompanyName());
        Mark('Open company name');
        ReadCalls(RecRef);
        ExpectReads(Observer);
    end;

    local procedure RunChangeCompany(OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
    begin
        RefSetup(OneRow);
        RecRef.Open(Database::"LT TI Read Row");
        Mark('Open');
        Keep(Format(RecRef.ChangeCompany(CompanyName())));
        Mark('ChangeCompany');
        ReadCalls(RecRef);
        ExpectReads(Observer);
    end;

    // The first company that is not the current one.
    local procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    // One row (Code B) or none in the other company; empties the log and the counters.
    local procedure OtherSetup(OneRow: Boolean; Other: Text[30])
    var
        Row: Record "LT TI Read Row";
    begin
        RefSetup(false);
        Row.ChangeCompany(Other);
        Row.DeleteAll();
        if OneRow then begin
            Row.Init();
            Row.Code := 'B';
            Row.Description := 'Beta';
            Row.Amount := 2;
            Row.Insert();
        end;
        Take();
    end;

    local procedure RunOpenOtherCompany(OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        Other: Text[30];
    begin
        Other := OtherCompany();
        OtherSetup(OneRow, Other);
        RecRef.Open(Database::"LT TI Read Row", false, Other);
        Mark('Open other company');
        ReadCalls(RecRef);
        ExpectReads(Observer);
    end;

    local procedure RunChangeToOtherCompany(OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        Other: Text[30];
    begin
        Other := OtherCompany();
        OtherSetup(OneRow, Other);
        RecRef.Open(Database::"LT TI Read Row");
        Mark('Open');
        Keep(Format(RecRef.ChangeCompany(Other)));
        Mark('ChangeCompany other');
        ReadCalls(RecRef);
        ExpectReads(Observer);
    end;

    local procedure RunGetTable(OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT TI Read Row";
        RecRef: RecordRef;
    begin
        RefSetup(OneRow);
        if Row.FindFirst() then;
        Take();
        RecRef.GetTable(Row);
        Mark('GetTable');
        ReadCalls(RecRef);
        ExpectReads(Observer);
    end;

    local procedure RunTemporary(OneRow: Boolean; var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RefSetup(false);
        RecRef.Open(Database::"LT TI Read Row", true);
        Mark('Open temporary');
        if OneRow then begin
            FldRef := RecRef.Field(1);
            FldRef.Value := 'B';
            FldRef := RecRef.Field(2);
            FldRef.Value := 'Beta';
            Mark('assign before Insert');
            RecRef.Insert();
            Keep('inserted' + Take());
        end;
        ReadCalls(RecRef);
        ExpectReads(Observer);
    end;

    [Test]
    procedure RecordRefOpenConstant_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunConstant(true, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes Code: A..C 1 73600 Yes Yes 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefOpenConstant_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunConstant(false, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'Yes 0 No No No No No No No 0 0 No No No Yes Code: A..C 0 73600 No No 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefOpenVariable_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVariable(true, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes Code: A..C 1 73600 Yes Yes 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefOpenVariable_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunVariable(false, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'Yes 0 No No No No No No No 0 0 No No No Yes Code: A..C 0 73600 No No 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefOpenCompany_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCompanyName(true, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes Code: A..C 1 73600 Yes Yes 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefOpenCompany_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCompanyName(false, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'Yes 0 No No No No No No No 0 0 No No No Yes Code: A..C 0 73600 No No 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefChangeCompany_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChangeCompany(true, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '57');
        Observer.Expect('results', 'Yes No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes Code: A..C 1 73600 Yes Yes 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefChangeCompany_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChangeCompany(false, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '57');
        Observer.Expect('results', 'Yes Yes 0 No No No No No No No 0 0 No No No Yes Code: A..C 0 73600 No No 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefOpenOtherCompany_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOpenOtherCompany(true, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Ignore('results');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefOpenOtherCompany_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunOpenOtherCompany(false, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Ignore('results');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefChangeToOtherCompany_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChangeToOtherCompany(true, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '57');
        Observer.Ignore('results');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefChangeToOtherCompany_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunChangeToOtherCompany(false, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '57');
        Observer.Ignore('results');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefGetTable_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGetTable(true, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes Yes Yes Yes Code: A..C 1 73600 Yes Yes 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefGetTable_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGetTable(false, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'Yes 0 No No No No No No No 0 0 No No No Yes Code: A..C 0 73600 No No 73600LT TI Read RowNo ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefTemporary_OneRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemporary(true, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '57');
        Observer.Expect('results', 'inserted[Row.OnBeforeInsert,Row.OnAfterInsert] No 1 Yes Yes Yes Yes Yes Yes Yes 0 0 Yes No Yes Yes Code: A..C 0 73600 Yes Yes 73600LT TI Read RowYes ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefTemporary_NoRow_ReadsRaiseNoTableEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemporary(false, Observer);
        Observer.Expect('raised', '<>');
        Observer.Expect('calls', '56');
        Observer.Expect('results', 'Yes 0 No No No No No No No 0 0 No No No Yes Code: A..C 0 73600 No No 73600LT TI Read RowYes ');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefWrites_RaiseTheirTableEvents()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RefSetup(true);
        RecRef.Open(Database::"LT TI Read Row");
        FldRef := RecRef.Field(1);
        FldRef.Value := 'D';
        RecRef.Insert();
        Observer.Observe('Insert', Take());
        FldRef.Value := 'E';
        RecRef.Insert(false);
        Observer.Observe('Insert false', Take());
        FldRef.Value := 'F';
        RecRef.Insert(true);
        Observer.Observe('Insert true', Take());
        FldRef := RecRef.Field(3);
        FldRef.Value := 10;
        RecRef.Modify();
        Observer.Observe('Modify', Take());
        RecRef.Modify(false);
        Observer.Observe('Modify false', Take());
        RecRef.Modify(true);
        Observer.Observe('Modify true', Take());
        FldRef := RecRef.Field(2);
        FldRef.Validate('Validated');
        Observer.Observe('FieldRef.Validate value', Take());
        FldRef.Validate();
        Observer.Observe('FieldRef.Validate no value', Take());
        FldRef := RecRef.Field(3);
        FldRef.Validate(11);
        Observer.Observe('FieldRef.Validate other field', Take());
        RecRef.Rename('G');
        Observer.Observe('Rename', Take());
        RecRef.Delete();
        Observer.Observe('Delete', Take());
        if RecRef.FindFirst() then;
        RecRef.Delete(false);
        Observer.Observe('Delete false', Take());
        if RecRef.FindFirst() then;
        RecRef.Delete(true);
        Observer.Observe('Delete true', Take());
        RecRef.Reset();
        FldRef := RecRef.Field(1);
        FldRef.Value := 'H';
        RecRef.Insert();
        Take();
        FldRef.SetRange('H');
        RecRef.DeleteAll();
        Observer.Observe('DeleteAll', Take());
        FldRef.SetRange();
        FldRef.Value := 'I';
        RecRef.Insert();
        Take();
        FldRef.SetRange('I');
        RecRef.DeleteAll(false);
        Observer.Observe('DeleteAll false', Take());
        FldRef.SetRange();
        FldRef.Value := 'J';
        RecRef.Insert();
        Take();
        FldRef.SetRange('J');
        RecRef.DeleteAll(true);
        Observer.Observe('DeleteAll true', Take());
        Observer.Expect('Insert', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('Insert false', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('Insert true', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('Modify', '[Row.OnBeforeModify,Row.OnAfterModify]');
        Observer.Expect('Modify false', '[Row.OnBeforeModify,Row.OnAfterModify]');
        Observer.Expect('Modify true', '[Row.OnBeforeModify,Row.OnAfterModify]');
        Observer.Expect('FieldRef.Validate value', '[Row.OnBeforeValidate,Row.OnAfterValidate]');
        Observer.Expect('FieldRef.Validate no value', '[Row.OnBeforeValidate,Row.OnAfterValidate]');
        Observer.Expect('FieldRef.Validate other field', '[]');
        Observer.Expect('Rename', '[Row.OnBeforeRename,Row.OnAfterRename]');
        Observer.Expect('Delete', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('Delete false', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('Delete true', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('DeleteAll', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('DeleteAll false', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Expect('DeleteAll true', '[Row.OnBeforeDelete,Row.OnAfterDelete]');
        Observer.Verify();
    end;

    // The control per way of opening: one Insert through each reference raises its events.
    [Test]
    procedure RecordRefOtherOpens_Insert_RaisesTableEvents()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT TI Read Row";
        Variable: RecordRef;
        Comp: RecordRef;
        Changed: RecordRef;
        FromRecord: RecordRef;
        Temp: RecordRef;
        TableNo: Integer;
    begin
        RefSetup(false);
        TableNo := Database::"LT TI Read Row";
        Variable.Open(TableNo);
        Observer.Observe('variable number', InsertThrough(Variable, 'K'));
        Comp.Open(TableNo, false, CompanyName());
        Observer.Observe('company name', InsertThrough(Comp, 'L'));
        Changed.Open(TableNo);
        Changed.ChangeCompany(CompanyName());
        Observer.Observe('ChangeCompany', InsertThrough(Changed, 'M'));
        FromRecord.GetTable(Row);
        Observer.Observe('GetTable', InsertThrough(FromRecord, 'N'));
        Temp.Open(TableNo, true);
        Observer.Observe('temporary', InsertThrough(Temp, 'O'));
        Observer.Expect('variable number', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('company name', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('ChangeCompany', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('GetTable', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Expect('temporary', '[Row.OnBeforeInsert,Row.OnAfterInsert]');
        Observer.Verify();
    end;

    local procedure InsertThrough(var RecRef: RecordRef; NewCode: Code[20]): Text
    var
        FldRef: FieldRef;
    begin
        FldRef := RecRef.Field(1);
        FldRef.Value := NewCode;
        RecRef.Insert();
        exit(Take());
    end;
}
