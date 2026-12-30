// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getfilters-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); FilterOrderSystemFieldObjects.al
// Probe: where do GetFilters, GetView and the error of a Find list filters on the system fields and on a FlowField without a CalcFormula, and what
// does the error of a Find say under MarkedOnly? Stored fields, FlowFilters and FlowFields are in FilterOrderFieldClassTests.al.
// Tokens of the order arguments: ST stored field, FF FlowFilter, FL FlowField, EX, XF, XL the same three of a table extension, RV SystemRowVersion,
//   SI SystemId, CA SystemCreatedAt, CB SystemCreatedBy, MA SystemModifiedAt, MB SystemModifiedBy, EB and LB a FlowField without a CalcFormula
//   declared before and after the other fields. The first argument is the order of the SetRange calls, the second the order BC listed.
// Results:
//   - SystemRowVersion comes first, as `timestamp` with field number 0.
//   - 29.0: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt and SystemModifiedBy come after the stored fields, in that order.
//     27.5 and 28.5: they come after the FlowFields, in the same order.
//   - A FlowField without a CalcFormula is listed with the FlowFields. FindFirst, FindLast, FindSet and Find('-') then fail with an error about
//     the Table object with ID 0; under MarkedOnly they raise the ordinary error with the filter list.
//   - The error of a Find does not show MarkedOnly; with no field filter in the current filter group it says that the table is empty.
//   - 29.0: the four user-name fields come after SystemModifiedBy, in number order.
//   - Extension fields of two apps: the fields of an app that the other depends on come first.
// Not measured: system field filters through a FieldRef or on a page; a FlowField without a CalcFormula with Count, IsEmpty or Next;
//   MarkedOnly with marked rows that the filter excludes.
// BC versions: system field, temporary and two-app cells 27.5, 28.5 and 29.0; user-name cells 29.0; FlowField-without-CalcFormula cells 28.5
//   and 29.0; MarkedOnly cells 28.5.

codeunit 88900 "GFS System Field Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        GuidTok: Label '{7E57C0DE-0000-4000-8000-00000000A0A0}', Locked = true;

    [Test]
    procedure SystemRowVersion_Stored()
    begin
        Single('RV,ST', 'RV,ST');
    end;

    [Test]
    procedure SystemRowVersion_FlowFilter()
    begin
        Single('RV,FF', 'RV,FF');
    end;

    [Test]
    procedure SystemRowVersion_FlowField()
    begin
        Single('RV,FL', 'RV,FL');
    end;

    [Test]
    procedure SystemRowVersion_SystemId()
    begin
        Single('RV,SI', 'RV,SI');
    end;

    [Test]
    procedure SystemRowVersion_ExtStored()
    begin
        Single('RV,EX', 'RV,EX');
    end;

    [Test]
    procedure SystemRowVersion_SetLast()
    begin
        Single('EX,RV', 'RV,EX');
    end;

    [Test]
    procedure CreatedAt_Stored()
    begin
        Single('CA,ST', 'ST,CA');
    end;

    [Test]
    procedure CreatedAt_FlowFilter()
    begin
#if BC29PLUS
        Single('CA,FF', 'CA,FF');
#else
        Single('CA,FF', 'FF,CA');
#endif
    end;

    [Test]
    procedure CreatedAt_FlowField()
    begin
#if BC29PLUS
        Single('CA,FL', 'CA,FL');
#else
        Single('CA,FL', 'FL,CA');
#endif
    end;

    [Test]
    procedure CreatedAt_SystemId()
    begin
        Single('CA,SI', 'SI,CA');
    end;

    [Test]
    procedure CreatedAt_ExtStored()
    begin
        Single('CA,EX', 'EX,CA');
    end;

    [Test]
    procedure CreatedBy_Stored()
    begin
        Single('CB,ST', 'ST,CB');
    end;

    [Test]
    procedure CreatedBy_FlowFilter()
    begin
#if BC29PLUS
        Single('CB,FF', 'CB,FF');
#else
        Single('CB,FF', 'FF,CB');
#endif
    end;

    [Test]
    procedure CreatedBy_FlowField()
    begin
#if BC29PLUS
        Single('CB,FL', 'CB,FL');
#else
        Single('CB,FL', 'FL,CB');
#endif
    end;

    [Test]
    procedure CreatedBy_SystemId()
    begin
        Single('CB,SI', 'SI,CB');
    end;

    [Test]
    procedure CreatedBy_ExtStored()
    begin
        Single('CB,EX', 'EX,CB');
    end;

    [Test]
    procedure ModifiedAt_Stored()
    begin
        Single('MA,ST', 'ST,MA');
    end;

    [Test]
    procedure ModifiedAt_FlowFilter()
    begin
#if BC29PLUS
        Single('MA,FF', 'MA,FF');
#else
        Single('MA,FF', 'FF,MA');
#endif
    end;

    [Test]
    procedure ModifiedAt_FlowField()
    begin
#if BC29PLUS
        Single('MA,FL', 'MA,FL');
#else
        Single('MA,FL', 'FL,MA');
#endif
    end;

    [Test]
    procedure ModifiedAt_SystemId()
    begin
        Single('MA,SI', 'SI,MA');
    end;

    [Test]
    procedure ModifiedAt_ExtStored()
    begin
        Single('MA,EX', 'EX,MA');
    end;

    [Test]
    procedure ModifiedBy_Stored()
    begin
        Single('MB,ST', 'ST,MB');
    end;

    [Test]
    procedure ModifiedBy_FlowFilter()
    begin
#if BC29PLUS
        Single('MB,FF', 'MB,FF');
#else
        Single('MB,FF', 'FF,MB');
#endif
    end;

    [Test]
    procedure ModifiedBy_FlowField()
    begin
#if BC29PLUS
        Single('MB,FL', 'MB,FL');
#else
        Single('MB,FL', 'FL,MB');
#endif
    end;

    [Test]
    procedure ModifiedBy_SystemId()
    begin
        Single('MB,SI', 'SI,MB');
    end;

    [Test]
    procedure ModifiedBy_ExtStored()
    begin
        Single('MB,EX', 'EX,MB');
    end;

    [Test]
    procedure SystemFields_Pairs()
    begin
        Initialize();
        Cell('CA,CB', 'CA,CB');
        Cell('CA,MA', 'CA,MA');
        Cell('CA,MB', 'CA,MB');
        Cell('CA,RV', 'RV,CA');
        Cell('CB,MA', 'CB,MA');
        Cell('CB,MB', 'CB,MB');
        Cell('CB,RV', 'RV,CB');
        Cell('MA,MB', 'MA,MB');
        Cell('MA,RV', 'RV,MA');
        Cell('MB,RV', 'RV,MB');
        Cell('RV,CA', 'RV,CA');
        Observer.Verify();
    end;

    [Test]
    procedure SystemFields_All()
    begin
        Single('CA,CB,MA,MB,RV,SI,ST,FF,FL,EX,XF,XL', AllOrder());
    end;

    [Test]
    procedure SystemFields_AllReversed()
    begin
        Single('XL,XF,EX,FL,FF,ST,SI,RV,MB,MA,CB,CA', AllOrder());
    end;

    [Test]
    procedure SystemFields_RecordRef()
    var
        Row: Record "GFS Row";
        RecRef: RecordRef;
        Filters: Text;
        Names: Text;
        Numbers: Text;
    begin
        Initialize();
        Apply(Row, 'CA,CB,MA,MB,RV,SI,ST,FF,FL,EX,XF,XL');
        Join(AllOrder(), Filters, Names, Numbers);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('names', RecRef.GetView(true));
        Observer.Observe('numbers', RecRef.GetView(false));
        asserterror RecRef.FindFirst();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('filters', Filters);
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(' + Names + ')');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(' + Numbers + ')');
        Observer.Expect('error', 'There is no GFS Row within the filter.\\Filters: ' + Filters);
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_CreatedAt_FlowFilter()
    begin
        Initialize();
#if BC29PLUS
        TempCell('CA,FF', 'CA,FF');
#else
        TempCell('CA,FF', 'FF,CA');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_SystemFields_All()
    begin
        Initialize();
        TempCell('CA,CB,MA,MB,RV,SI,ST,FF,FL,EX,XF,XL', AllOrder());
        Observer.Verify();
    end;

#if BC29PLUS
    // The user-name fields SystemCreatedByUserName, SystemCreatedByFullName, SystemModifiedByUserName and SystemModifiedByFullName.
    [Test]
    procedure UserName_Created_WithEachClass()
    begin
        Initialize();
        Cell('UN', 'UN');
        Cell('UN,ST', 'ST,UN');
        Cell('UN,FF', 'UN,FF');
        Cell('UN,FL', 'UN,FL');
        Cell('UN,EX', 'EX,UN');
        Cell('UN,XF', 'UN,XF');
        Cell('UN,XL', 'UN,XL');
        Cell('UN,SI', 'SI,UN');
        Cell('UN,CA', 'CA,UN');
        Cell('UN,RV', 'RV,UN');
        Observer.Verify();
    end;

    [Test]
    procedure UserName_Modified_WithEachClass()
    begin
        Initialize();
        Cell('MN,ST', 'ST,MN');
        Cell('MN,FF', 'MN,FF');
        Cell('MN,FL', 'MN,FL');
        Cell('MN,EX', 'EX,MN');
        Cell('MN,SI', 'SI,MN');
        Cell('MN,UN', 'UN,MN');
        Observer.Verify();
    end;

    [Test]
    procedure UserName_Several()
    begin
        Initialize();
        Cell('MF,MN,CF,UN', 'UN,CF,MN,MF');
        Cell('FL,FF,UN', 'UN,FF,FL');
        Observer.Verify();
    end;

    [Test]
    procedure UserName_AllFields()
    begin
        Single('UN,CF,MN,MF,CA,CB,MA,MB,RV,SI,ST,FF,FL,EX,XF,XL', 'RV,ST,EX,SI,CA,CB,MA,MB,UN,CF,MN,MF,FF,XF,FL,XL');
    end;

    [Test]
    procedure UserName_AllFieldsReversed()
    begin
        Single('XL,XF,EX,FL,FF,ST,SI,RV,MB,MA,CB,CA,MF,MN,CF,UN', 'RV,ST,EX,SI,CA,CB,MA,MB,UN,CF,MN,MF,FF,XF,FL,XL');
    end;

    [Test]
    procedure UserName_RecordRef()
    var
        Row: Record "GFS Row";
        RecRef: RecordRef;
        Filters: Text;
        Names: Text;
        Numbers: Text;
    begin
        Initialize();
        Apply(Row, 'UN,CF,MN,MF,CA,CB,MA,MB,RV,SI,ST,FF,FL,EX,XF,XL');
        Join('RV,ST,EX,SI,CA,CB,MA,MB,UN,CF,MN,MF,FF,XF,FL,XL', Filters, Names, Numbers);
        RecRef.GetTable(Row);
        Observer.Observe('filters', RecRef.GetFilters());
        Observer.Observe('names', RecRef.GetView(true));
        Observer.Observe('numbers', RecRef.GetView(false));
        asserterror RecRef.FindFirst();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('filters', Filters);
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(' + Names + ')');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field1) WHERE(' + Numbers + ')');
        Observer.Expect('error', 'There is no GFS Row within the filter.\\Filters: ' + Filters);
        Observer.Verify();
    end;

    [Test]
    procedure UserName_Temporary()
    begin
        Initialize();
        TempCell('UN,ST', 'ST,UN');
        Observer.Verify();
    end;

    // Find('=') names the record; every other Find lists the filter.
    [Test]
    procedure UserName_FindMethods()
    var
        Row: Record "GFS Row";
    begin
        Initialize();
        Apply(Row, 'UN');
        asserterror Row.FindFirst();
        FindError('FindFirst', 'DB:NothingInsideFilter', 'There is no GFS Row within the filter.\\Filters: Created By (User Name): U');
        asserterror Row.FindLast();
        FindError('FindLast', 'DB:NothingInsideFilter', 'There is no GFS Row within the filter.\\Filters: Created By (User Name): U');
        asserterror Row.FindSet();
        FindError('FindSet', 'DB:NothingInsideFilter', 'There is no GFS Row within the filter.\\Filters: Created By (User Name): U');
        Observer.Verify();
    end;

    local procedure FindError(Name: Text; Code: Text; Message: Text)
    begin
        Observer.Observe(Name + ' code', GetLastErrorCode());
        Observer.Observe(Name + ' error', GetLastErrorText());
        Observer.Expect(Name + ' code', Code);
        Observer.Expect(Name + ' error', Message);
    end;
#endif

    // Extension fields of two apps (the helper apps XApp B, C and D). XApp B and D do not depend on each other; XApp C depends on both.
    [Test]
    procedure TwoApps_Independent()
    var
        Row: Record "FIX XA Host BD";
    begin
        Initialize();
        Row.SetRange("FIX XD High", 2);
        Row.SetRange("FIX XB High", 1);
        asserterror Row.FindFirst();
        TwoApps(Row.GetFilters(), Row.GetView(true), Row.GetView(false), 'FIX XA Host BD', 'FIX XB High: 1, FIX XD High: 2',
            'FIX XB High=FILTER(1),FIX XD High=FILTER(2)', 'Field93989=1(1),Field54179=1(2)');
        Observer.Verify();
    end;

    [Test]
    procedure TwoApps_DependentBC()
    var
        Row: Record "FIX XA Host BC";
    begin
        Initialize();
        Row.SetRange(SystemId, GuidTok);
        Row.SetRange("FIX XC Low", 4);
        Row.SetRange("FIX XB Low", 3);
        Row.SetRange("FIX XC High", 2);
        Row.SetRange("FIX XB High", 1);
        Row.SetRange(E, 5);
        asserterror Row.FindFirst();
        TwoApps(Row.GetFilters(), Row.GetView(true), Row.GetView(false), 'FIX XA Host BC',
            'E: 5, FIX XB High: 1, FIX XB Low: 3, FIX XC High: 2, FIX XC Low: 4, System ID: ' + GuidTok,
            'E=FILTER(5),FIX XB High=FILTER(1),FIX XB Low=FILTER(3),FIX XC High=FILTER(2),FIX XC Low=FILTER(4),System ID=FILTER(' + GuidTok + ')',
            'Field5=1(5),Field93989=1(1),Field93988=1(3),Field54159=1(2),Field54158=1(4),Field2000000000=1(' + GuidTok + ')');
        Observer.Verify();
    end;

    [Test]
    procedure TwoApps_DependentDC()
    var
        Row: Record "FIX XA Host DC";
    begin
        Initialize();
        Row.SetRange(SystemId, GuidTok);
        Row.SetRange("FIX XC Low", 4);
        Row.SetRange("FIX XD Low", 3);
        Row.SetRange("FIX XC High", 2);
        Row.SetRange("FIX XD High", 1);
        Row.SetRange(E, 5);
        asserterror Row.FindFirst();
        TwoApps(Row.GetFilters(), Row.GetView(true), Row.GetView(false), 'FIX XA Host DC',
            'E: 5, FIX XD High: 1, FIX XD Low: 3, FIX XC High: 2, FIX XC Low: 4, System ID: ' + GuidTok,
            'E=FILTER(5),FIX XD High=FILTER(1),FIX XD Low=FILTER(3),FIX XC High=FILTER(2),FIX XC Low=FILTER(4),System ID=FILTER(' + GuidTok + ')',
            'Field5=1(5),Field54179=1(1),Field54178=1(3),Field54159=1(2),Field54158=1(4),Field2000000000=1(' + GuidTok + ')');
        Observer.Verify();
    end;

    // Call after the asserterror of the Find, so that the last error is the Find's.
    local procedure TwoApps(Filters: Text; Names: Text; Numbers: Text; TableName: Text; ExpFilters: Text; ExpNames: Text; ExpNumbers: Text)
    begin
        Observer.Observe('filters', Filters);
        Observer.Observe('names', Names);
        Observer.Observe('numbers', Numbers);
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('filters', ExpFilters);
        Observer.Expect('names', 'VERSION(1) SORTING(C) WHERE(' + ExpNames + ')');
        Observer.Expect('numbers', 'VERSION(1) SORTING(Field3) WHERE(' + ExpNumbers + ')');
        Observer.Expect('error', 'There is no ' + TableName + ' within the filter.\\Filters: ' + ExpFilters);
    end;

    local procedure TempCell(SetOrder: Text; BcOrder: Text)
    var
        Row: Record "GFS Row" temporary;
        Filters: Text;
        Names: Text;
        Numbers: Text;
    begin
        Apply(Row, SetOrder);
        Join(BcOrder, Filters, Names, Numbers);
        Observer.Observe(SetOrder + ' filters', Row.GetFilters());
        Observer.Observe(SetOrder + ' names', Row.GetView(true));
        Observer.Observe(SetOrder + ' numbers', Row.GetView(false));
        asserterror Row.FindFirst();
        Observer.Observe(SetOrder + ' error', GetLastErrorText());
        Observer.Expect(SetOrder + ' filters', Filters);
        Observer.Expect(SetOrder + ' names', 'VERSION(1) SORTING(Id) WHERE(' + Names + ')');
        Observer.Expect(SetOrder + ' numbers', 'VERSION(1) SORTING(Field1) WHERE(' + Numbers + ')');
        Observer.Expect(SetOrder + ' error', 'There is no GFS Row within the filter.\\Filters: ' + Filters);
    end;

    local procedure AllOrder(): Text
    begin
#if BC29PLUS
        exit('RV,ST,EX,SI,CA,CB,MA,MB,FF,XF,FL,XL');
#else
        exit('RV,ST,EX,FF,XF,FL,XL,SI,CA,CB,MA,MB');
#endif
    end;

    local procedure Initialize()
    var
        Row: Record "GFS Row";
    begin
        Clear(Observer);
        Row.DeleteAll();
    end;

    local procedure Single(SetOrder: Text; BcOrder: Text)
    begin
        Initialize();
        Cell(SetOrder, BcOrder);
        Observer.Verify();
    end;

    local procedure Cell(SetOrder: Text; BcOrder: Text)
    var
        Row: Record "GFS Row";
        Filters: Text;
        Names: Text;
        Numbers: Text;
    begin
        Apply(Row, SetOrder);
        Join(BcOrder, Filters, Names, Numbers);
        Observer.Observe(SetOrder + ' filters', Row.GetFilters());
        Observer.Observe(SetOrder + ' names', Row.GetView(true));
        Observer.Observe(SetOrder + ' numbers', Row.GetView(false));
        asserterror Row.FindFirst();
        Observer.Observe(SetOrder + ' error', GetLastErrorText());
        Observer.Expect(SetOrder + ' filters', Filters);
        Observer.Expect(SetOrder + ' names', 'VERSION(1) SORTING(Id) WHERE(' + Names + ')');
        Observer.Expect(SetOrder + ' numbers', 'VERSION(1) SORTING(Field1) WHERE(' + Numbers + ')');
        Observer.Expect(SetOrder + ' error', 'There is no GFS Row within the filter.\\Filters: ' + Filters);
    end;

    local procedure Join(BcOrder: Text; var Filters: Text; var Names: Text; var Numbers: Text)
    var
        Token: Text;
    begin
        foreach Token in BcOrder.Split(',') do
            case Token of
                'RV':
                    Add(Filters, Names, Numbers, 'timestamp', '0', '5', '5');
                'ST':
                    Add(Filters, Names, Numbers, 'Stored Code', '2', 'S', 'S');
                'FF':
                    Add(Filters, Names, Numbers, 'Day Filter', '3', '1', '1');
                'FL':
                    Add(Filters, Names, Numbers, 'Total', '4', '0', '0');
                'EX':
                    Add(Filters, Names, Numbers, 'Ext Code', '87470', 'E', 'E');
                'XF':
                    Add(Filters, Names, Numbers, 'Ext Filter', '87471', '2', '2');
                'XL':
                    Add(Filters, Names, Numbers, 'Ext Total', '87472', '3', '3');
                'SI':
                    Add(Filters, Names, Numbers, 'System ID', '2000000000', GuidTok, GuidTok);
                'CA':
                    Add(Filters, Names, Numbers, 'Created At', '2000000001', '02/01/20 12:00 PM', '2020-02-01T12:00:00Z');
                'CB':
                    Add(Filters, Names, Numbers, 'Created By', '2000000002', GuidTok, GuidTok);
                'MA':
                    Add(Filters, Names, Numbers, 'Modified At', '2000000003', '02/01/20 12:00 PM', '2020-02-01T12:00:00Z');
                'MB':
                    Add(Filters, Names, Numbers, 'Modified By', '2000000004', GuidTok, GuidTok);
                'UN':
                    Add(Filters, Names, Numbers, 'Created By (User Name)', '2000000005', 'U', 'U');
                'CF':
                    Add(Filters, Names, Numbers, 'Created By (Full Name)', '2000000006', 'F', 'F');
                'MN':
                    Add(Filters, Names, Numbers, 'Modified By (User Name)', '2000000007', 'M', 'M');
                'MF':
                    Add(Filters, Names, Numbers, 'Modified By (Full Name)', '2000000008', 'G', 'G');
            end;
    end;

    local procedure Add(var Filters: Text; var Names: Text; var Numbers: Text; Name: Text; Number: Text; Shown: Text; InView: Text)
    begin
        if Filters <> '' then begin
            Filters += ', ';
            Names += ',';
            Numbers += ',';
        end;
        Filters += Name + ': ' + Shown;
        Names += Name + '=FILTER(' + InView + ')';
        Numbers += 'Field' + Number + '=1(' + InView + ')';
    end;

    local procedure Apply(var Row: Record "GFS Row"; SetOrder: Text)
    var
        Token: Text;
        Id: Guid;
        Moment: DateTime;
        Version: BigInteger;
    begin
        Id := GuidTok;
        Moment := CreateDateTime(DMY2Date(1, 2, 2020), 120000T);
        Version := 5;
        foreach Token in SetOrder.Split(',') do
            case Token of
                'CA':
                    Row.SetRange(SystemCreatedAt, Moment);
                'CB':
                    Row.SetRange(SystemCreatedBy, Id);
                'MA':
                    Row.SetRange(SystemModifiedAt, Moment);
                'MB':
                    Row.SetRange(SystemModifiedBy, Id);
                'RV':
                    Row.SetRange(SystemRowVersion, Version);
                'SI':
                    Row.SetRange(SystemId, Id);
                'ST':
                    Row.SetRange("Stored Code", 'S');
                'FF':
                    Row.SetRange("Day Filter", 1);
                'FL':
                    Row.SetRange(Total, 0);
                'EX':
                    Row.SetRange("Ext Code", 'E');
                'XF':
                    Row.SetRange("Ext Filter", 2);
                'XL':
                    Row.SetRange("Ext Total", 3);
#if BC29PLUS
                'UN':
                    Row.SetRange(SystemCreatedByUserName, 'U');
                'CF':
                    Row.SetRange(SystemCreatedByFullName, 'F');
                'MN':
                    Row.SetRange(SystemModifiedByUserName, 'M');
                'MF':
                    Row.SetRange(SystemModifiedByFullName, 'G');
#endif
            end;
    end;
}

codeunit 88901 "GFS Bare FlowField Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure BareFlowField_Order()
    var
        Row: Record "GFS Bare";
        RecRef: RecordRef;
    begin
        Clear(Observer);
        Order('EB', 'Early Bare: 7', 'Early Bare=FILTER(7)', 'Field2=1(7)');
        Order('EB,FF', 'Day Filter: 1, Early Bare: 7', 'Day Filter=FILTER(1),Early Bare=FILTER(7)', 'Field3=1(1),Field2=1(7)');
        Order('EB,ST', 'Stored Code: S, Early Bare: 7', 'Stored Code=FILTER(S),Early Bare=FILTER(7)', 'Field4=1(S),Field2=1(7)');
        Order('FL,EB', 'Early Bare: 7, Total: 0', 'Early Bare=FILTER(7),Total=FILTER(0)', 'Field2=1(7),Field5=1(0)');
        Order('LB,FF', 'Day Filter: 1, Late Bare: 8', 'Day Filter=FILTER(1),Late Bare=FILTER(8)', 'Field3=1(1),Field6=1(8)');
        Order('LB,ST', 'Stored Code: S, Late Bare: 8', 'Stored Code=FILTER(S),Late Bare=FILTER(8)', 'Field4=1(S),Field6=1(8)');
        Order('LB,FL', 'Total: 0, Late Bare: 8', 'Total=FILTER(0),Late Bare=FILTER(8)', 'Field5=1(0),Field6=1(8)');
        Order('LB,EB', 'Early Bare: 7, Late Bare: 8', 'Early Bare=FILTER(7),Late Bare=FILTER(8)', 'Field2=1(7),Field6=1(8)');
        Order('LB,FL,ST,FF,EB', 'Stored Code: S, Day Filter: 1, Early Bare: 7, Total: 0, Late Bare: 8',
            'Stored Code=FILTER(S),Day Filter=FILTER(1),Early Bare=FILTER(7),Total=FILTER(0),Late Bare=FILTER(8)',
            'Field4=1(S),Field3=1(1),Field2=1(7),Field5=1(0),Field6=1(8)');

        Apply(Row, 'LB,FL,ST,FF,EB');
        RecRef.GetTable(Row);
        Observer.Observe('RecordRef filters', RecRef.GetFilters());
        Observer.Observe('RecordRef names', RecRef.GetView(true));
        Observer.Observe('RecordRef numbers', RecRef.GetView(false));
        Observer.Expect('RecordRef filters', 'Stored Code: S, Day Filter: 1, Early Bare: 7, Total: 0, Late Bare: 8');
        Observer.Expect('RecordRef names',
            'VERSION(1) SORTING(Id) WHERE(Stored Code=FILTER(S),Day Filter=FILTER(1),Early Bare=FILTER(7),Total=FILTER(0),Late Bare=FILTER(8))');
        Observer.Expect('RecordRef numbers', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(S),Field3=1(1),Field2=1(7),Field5=1(0),Field6=1(8))');
        Observer.Verify();
    end;

    [Test]
    procedure BareFlowField_FindError()
    var
        Row: Record "GFS Bare";
    begin
        Clear(Observer);
        Apply(Row, 'EB');
        asserterror Row.FindFirst();
        Observer.Observe('names the ID 0', Format(StrPos(GetLastErrorText(), 'the ID 0') > 0));
        Observer.Expect('names the ID 0', 'Yes');
        Observer.Verify();
    end;

    // Without MarkedOnly every Find but Find('=') raises the error about the Table object with ID 0, next to any other filter.
    [Test]
    procedure BareFlowField_FindMethods_Plain()
    begin
        Clear(Observer);
        PlainFinds('EB,FF,FL');
        PlainFinds('LB,FF,FL');
        PlainFinds('EB,FL');
        Observer.Verify();
    end;

    [Test]
    procedure BareFlowField_FindMethods_MarkedOnly()
    begin
        Clear(Observer);
        MarkedFinds('EB', 'Early Bare: 7');
        MarkedFinds('EB,FF', 'Day Filter: 1, Early Bare: 7');
        MarkedFinds('EB,FL', 'Early Bare: 7, Total: 0');
        MarkedFinds('EB,FF,FL', 'Day Filter: 1, Early Bare: 7, Total: 0');
        MarkedFinds('LB,FF,FL', 'Day Filter: 1, Total: 0, Late Bare: 8');
        Observer.Verify();
    end;

    local procedure PlainFinds(SetOrder: Text)
    var
        Row: Record "GFS Bare";
    begin
        Apply(Row, SetOrder);
        asserterror Row.FindFirst();
        ObjectZero(SetOrder + ' FindFirst');
        asserterror Row.FindLast();
        ObjectZero(SetOrder + ' FindLast');
        asserterror Row.FindSet();
        ObjectZero(SetOrder + ' FindSet');
        asserterror Row.Find('-');
        ObjectZero(SetOrder + ' -');
        asserterror Row.Find('=');
        FindError(SetOrder + ' =', 'DB:RecordNotFound', 'The GFS Bare does not exist. Identification fields and values: Id=''0''');
    end;

    // The rest of the text names the calling object and the compiler's version.
    local procedure ObjectZero(Name: Text)
    begin
        Observer.Observe(Name + ' code', GetLastErrorCode());
        Observer.Observe(Name + ' names the ID 0', Format(StrPos(GetLastErrorText(), 'the Table object with the ID 0') > 0));
        Observer.Expect(Name + ' code', 'AL:MetadataNotFound');
        Observer.Expect(Name + ' names the ID 0', 'Yes');
    end;

    local procedure MarkedFinds(SetOrder: Text; Filters: Text)
    var
        Row: Record "GFS Bare";
        Within: Text;
    begin
        Apply(Row, SetOrder);
        Row.MarkedOnly(true);
        Within := 'There is no GFS Bare within the filter.\\Filters: ' + Filters;
        asserterror Row.FindFirst();
        FindError(SetOrder + ' FindFirst', 'DB:NothingInsideFilter', Within);
        asserterror Row.FindLast();
        FindError(SetOrder + ' FindLast', 'DB:NothingInsideFilter', Within);
        asserterror Row.FindSet();
        FindError(SetOrder + ' FindSet', 'DB:NothingInsideFilter', Within);
        asserterror Row.Find('-');
        FindError(SetOrder + ' -', 'DB:NothingInsideFilter', Within);
        asserterror Row.Find('=');
        FindError(SetOrder + ' =', 'DB:RecordNotFound', 'The GFS Bare does not exist. Identification fields and values: Id=''0''');
    end;

    local procedure FindError(Name: Text; Code: Text; Message: Text)
    begin
        Observer.Observe(Name + ' code', GetLastErrorCode());
        Observer.Observe(Name + ' error', GetLastErrorText());
        Observer.Expect(Name + ' code', Code);
        Observer.Expect(Name + ' error', Message);
    end;

    local procedure Order(SetOrder: Text; Filters: Text; Names: Text; Numbers: Text)
    var
        Row: Record "GFS Bare";
    begin
        Apply(Row, SetOrder);
        Observer.Observe(SetOrder + ' filters', Row.GetFilters());
        Observer.Observe(SetOrder + ' names', Row.GetView(true));
        Observer.Observe(SetOrder + ' numbers', Row.GetView(false));
        Observer.Expect(SetOrder + ' filters', Filters);
        Observer.Expect(SetOrder + ' names', 'VERSION(1) SORTING(Id) WHERE(' + Names + ')');
        Observer.Expect(SetOrder + ' numbers', 'VERSION(1) SORTING(Field1) WHERE(' + Numbers + ')');
    end;

    local procedure Apply(var Row: Record "GFS Bare"; SetOrder: Text)
    var
        Token: Text;
    begin
        foreach Token in SetOrder.Split(',') do
            case Token of
                'EB':
                    Row.SetRange("Early Bare", 7);
                'LB':
                    Row.SetRange("Late Bare", 8);
                'FF':
                    Row.SetRange("Day Filter", 1);
                'ST':
                    Row.SetRange("Stored Code", 'S');
                'FL':
                    Row.SetRange(Total, 0);
            end;
    end;
}

codeunit 88903 "GFS Marked Find Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        EmptyTok: Label 'The GFS Row table is empty.', Locked = true;
        WithinTok: Label 'There is no GFS Row within the filter.\\Filters: Stored Code: S', Locked = true;
        NotExistTok: Label 'The GFS Row does not exist. Identification fields and values: Id=''%1''', Locked = true;

    [Test]
    procedure MarkedOnly_NoFilter_FindError()
    var
        Row: Record "GFS Row";
    begin
        Initialize();
        Row.MarkedOnly(true);
        Finds('empty', Row, EmptyTok);
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_UnmarkedRow_FindError()
    var
        Row: Record "GFS Row";
        Filtered: Record "GFS Row";
    begin
        Initialize();
        Row.MarkedOnly(true);
        SeededFinds('no filter', Row, EmptyTok);
        Filtered.SetRange("Stored Code", 'S');
        Filtered.MarkedOnly(true);
        SeededFinds('filter', Filtered, WithinTok);
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_FindMethods()
    var
        Row: Record "GFS Row";
        Filtered: Record "GFS Row";
    begin
        Initialize();
        Row.MarkedOnly(true);
        FindArguments('no filter', Row, EmptyTok);
        Filtered.SetRange("Stored Code", 'S');
        Filtered.MarkedOnly(true);
        FindArguments('filter', Filtered, WithinTok);
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_Temporary_FindError()
    var
        Row: Record "GFS Row" temporary;
        Filtered: Record "GFS Row" temporary;
        Filled: Record "GFS Row" temporary;
    begin
        Initialize();
        Row.MarkedOnly(true);
        Finds('no filter', Row, EmptyTok);
        FindArguments('no filter', Row, EmptyTok);
        Filtered.SetRange("Stored Code", 'S');
        Filtered.MarkedOnly(true);
        Finds('filter', Filtered, WithinTok);
        FindArguments('filter', Filtered, WithinTok);
        Filled.Id := 1;
        Filled."Stored Code" := 'S';
        Filled.Insert();
        Filled.SetRange("Stored Code", 'S');
        Filled.MarkedOnly(true);
        Finds('unmarked row', Filled, WithinTok);
        asserterror Filled.Find('=');
        Check('unmarked row =', StrSubstNo(NotExistTok, 1));
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_RecordRef_FindError()
    var
        RecRef: RecordRef;
        Filtered: RecordRef;
    begin
        Initialize();
        RecRef.Open(Database::"GFS Row");
        RecRef.MarkedOnly(true);
        RefFinds('no filter', RecRef, EmptyTok);
        Filtered.Open(Database::"GFS Row");
        Filtered.Field(2).SetRange('S');
        Filtered.MarkedOnly(true);
        RefFinds('filter', Filtered, WithinTok);
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_OtherGroup_FindError()
    var
        InGroup: Record "GFS Row";
        BackInGroup0: Record "GFS Row";
        ReadInGroup2: Record "GFS Row";
    begin
        Initialize();
        InGroup.FilterGroup(2);
        InGroup.SetRange("Stored Code", 'S');
        InGroup.MarkedOnly(true);
        Finds('read in the group of the filter', InGroup, WithinTok);
        BackInGroup0.FilterGroup(2);
        BackInGroup0.SetRange("Stored Code", 'S');
        BackInGroup0.FilterGroup(0);
        BackInGroup0.MarkedOnly(true);
        Finds('set in group 2, read in group 0', BackInGroup0, EmptyTok);
        ReadInGroup2.SetRange("Stored Code", 'S');
        ReadInGroup2.MarkedOnly(true);
        ReadInGroup2.FilterGroup(2);
        Finds('set in group 0, read in group 2', ReadInGroup2, EmptyTok);
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_FindDirections_NoFilter()
    var
        Row: Record "GFS Row";
    begin
        Initialize();
        Row.MarkedOnly(true);
        Directions(Row);
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_FindDirections_OneFilter()
    var
        Row: Record "GFS Row";
    begin
        Initialize();
        Row.SetRange("Stored Code", 'S');
        Row.MarkedOnly(true);
        Directions(Row);
        Observer.Verify();
    end;

    // These Finds name the record, with and without a filter.
    local procedure Directions(var Row: Record "GFS Row")
    var
        NotExistTok2: Label 'The GFS Row does not exist. %1\\Identification fields and values:\\Id=''0''', Locked = true;
    begin
        asserterror Row.Find('>');
        Check('>', StrSubstNo(NotExistTok2, '>'));
        asserterror Row.Find('<');
        Check('<', StrSubstNo(NotExistTok2, '<'));
        asserterror Row.Find('>=');
        Check('>=', StrSubstNo(NotExistTok, 0));
        asserterror Row.Find('<=');
        Check('<=', StrSubstNo(NotExistTok, 0));
        asserterror Row.Find('=><');
        Check('=><', StrSubstNo(NotExistTok2, '=><'));
    end;

    local procedure Initialize()
    var
        Row: Record "GFS Row";
    begin
        Clear(Observer);
        Row.DeleteAll();
    end;

    local procedure Check(Name: Text; Expected: Text)
    begin
        Observer.Observe(Name, GetLastErrorText());
        Observer.Expect(Name, Expected);
    end;

    local procedure Finds(Name: Text; var Row: Record "GFS Row"; Expected: Text)
    begin
        asserterror Row.FindFirst();
        Check(Name + ' FindFirst', Expected);
        asserterror Row.FindLast();
        Check(Name + ' FindLast', Expected);
        asserterror Row.FindSet();
        Check(Name + ' FindSet', Expected);
    end;

    // Find('=') names the record instead of the filters.
    local procedure FindArguments(Name: Text; var Row: Record "GFS Row"; Expected: Text)
    begin
        asserterror Row.Find('=');
        Check(Name + ' =', StrSubstNo(NotExistTok, 0));
        asserterror Row.Find('-');
        Check(Name + ' -', Expected);
        asserterror Row.Find('+');
        Check(Name + ' +', Expected);
    end;

    // asserterror rolls the insert back, so every Find gets the row again.
    local procedure SeededFinds(Name: Text; var Row: Record "GFS Row"; Expected: Text)
    begin
        Seed();
        asserterror Row.FindFirst();
        Check(Name + ' FindFirst', Expected);
        Seed();
        asserterror Row.FindLast();
        Check(Name + ' FindLast', Expected);
        Seed();
        asserterror Row.FindSet();
        Check(Name + ' FindSet', Expected);
    end;

    local procedure Seed()
    var
        Seeder: Record "GFS Row";
    begin
        Seeder.Id := 1;
        Seeder."Stored Code" := 'S';
        if Seeder.Insert() then;
    end;

    local procedure RefFinds(Name: Text; var RecRef: RecordRef; Expected: Text)
    begin
        asserterror RecRef.FindFirst();
        Check(Name + ' FindFirst', Expected);
        asserterror RecRef.FindLast();
        Check(Name + ' FindLast', Expected);
        asserterror RecRef.FindSet();
        Check(Name + ' FindSet', Expected);
        asserterror RecRef.Find('=');
        Check(Name + ' =', StrSubstNo(NotExistTok, 0));
        asserterror RecRef.Find('-');
        Check(Name + ' -', Expected);
        asserterror RecRef.Find('+');
        Check(Name + ' +', Expected);
    end;
}
