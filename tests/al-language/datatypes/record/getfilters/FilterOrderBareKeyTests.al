// Which filters fix one record when a Find also has a filter on a FlowField without a CalcFormula ("Early Bare"): key
// shapes, secondary keys and system fields, the current key and its direction, the way the one value is written, and
// MarkedOnly over a matching row. Fixtures used: Probe Observer (codeunit 69160); "GFS Bare"
// (FilterOrderSystemFieldObjects.al) and the tables of FilterOrderBareKeyObjects.al.
// Not measured: a fixed record with a row that matches the other filters. Every form but '=' then ends in a .NET
// exception that asserterror does not catch.
codeunit 88905 "GFS Key Find Form Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        GuidTok: Label '{7E57C0DE-0000-4000-8000-00000000A0A0}', Locked = true;
        OtherGuidTok: Label '{7E57C0DE-0000-4000-8000-00000000B0B0}', Locked = true;
        ThirdGuidTok: Label '{7E57C0DE-0000-4000-8000-00000000C0C0}', Locked = true;
        WithinTok: Label 'There is no %1 within the filter.\\Filters: %2', Locked = true;
        NotExistTok: Label 'The %1 does not exist. Identification fields and values: %2', Locked = true;
        DirectionTok: Label 'The %1 does not exist. %2\\Identification fields and values:\\%3', Locked = true;

    [Test]
    procedure CompositeKey_AllFields()
    var
        Seed: Integer;
    begin
        Clear(Observer);
        for Seed := 0 to 1 do begin
            TwoCells(true, true, Seed);
            FiveCells(true, true, true, Seed);
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CompositeKey_NotAllFields()
    var
        Seed: Integer;
    begin
        Clear(Observer);
        for Seed := 0 to 1 do begin
            // all but the first, all but the last, none
            TwoCells(false, true, Seed);
            TwoCells(true, false, Seed);
            TwoCells(false, false, Seed);
            FiveCells(false, true, true, Seed);
            FiveCells(true, true, false, Seed);
            FiveCells(false, false, false, Seed);
        end;
        Observer.Verify();
    end;

    // Only SystemId fixes a record. A unique secondary key does not.
    [Test]
    procedure SecondaryKeysAndSystemFields()
    var
        Spec: Text;
        Seed: Integer;
    begin
        Clear(Observer);
        foreach Spec in 'U1,UA,UB,UAUB,N,SC,SB,SM,SMB,RV,ID'.Split(',') do
            for Seed := 0 to 1 do
                ValueCells(Spec, Seed);
        Observer.Verify();
    end;

    [Test]
    procedure CurrentKeyAndDirection()
    var
        CurKey: Text;
        Spec: Text;
        Ascending: Integer;
        Seed: Integer;
    begin
        Clear(Observer);
        foreach CurKey in 'unset,pk,n,u1,u2'.Split(',') do
            for Ascending := 0 to 1 do
                foreach Spec in 'none,KV,PK,ID,PKKV'.Split(',') do
                    for Seed := 0 to 1 do
                        OrderCells(CurKey, Ascending = 1, Spec, Seed);
        Observer.Verify();
    end;

    // SetRange with one or two equal values, '=V', 'V', '%1' and any number of equal alternatives fix the record.
    // 'V..V' alone and 'V|W' do not.
    [Test]
    procedure OneValue_IntegerKey()
    var
        Way: Text;
        Seed: Integer;
    begin
        Clear(Observer);
        foreach Way in 'sr1,sr2,eq,plain,range,or,ph,or3,or4,rv,vr,eqmix,ph3,vw,vvw,wvv'.Split(',') do
            for Seed := 0 to 1 do
                IntegerCells(Way, Seed);
        Observer.Verify();
    end;

    // '@V' on a Code key does not fix the record.
    [Test]
    procedure OneValue_CodeKey()
    var
        Way: Text;
        Seed: Integer;
    begin
        Clear(Observer);
        foreach Way in 'sr1,sr2,eq,plain,range,or,ph,at,or3,or4,rv,vr,eqmix,ph3,vw,vvw,wvv'.Split(',') do
            for Seed := 0 to 1 do
                CodeCells(Way, Seed);
        Observer.Verify();
    end;

    [Test]
    procedure OneValue_SystemId()
    var
        Way: Text;
        Seed: Integer;
    begin
        Clear(Observer);
        foreach Way in 'sr1,sr2,eq,plain,range,or,ph,or3,or4,rv,vr,eqmix,ph3,vw,vvw,wvv'.Split(',') do
            for Seed := 0 to 1 do
                GuidCells(Way, Seed);
        Observer.Verify();
    end;

    [Test]
    procedure OneValue_AtSignRefusedBySetFilter()
    var
        Row: Record "GFS Bare";
        Sec: Record "GFS Key Sec";
    begin
        asserterror Row.SetFilter(Id, '@55');
        if GetLastErrorCode() <> 'Filter:CSide' then
            Error('Integer: %1', GetLastErrorCode());
        asserterror Sec.SetFilter(SystemId, '@' + GuidTok);
        if GetLastErrorCode() <> 'Filter:CSide' then
            Error('SystemId: %1', GetLastErrorCode());
    end;

    // A marked row that matches the stored filters makes MarkedOnly raise the ID 0 error. An unmarked one does not.
    [Test]
    procedure MarkedOnly_MatchingRow()
    var
        Row: Record "GFS Bare";
        Form: Text;
        Marked: Integer;
    begin
        Clear(Observer);
        for Marked := 0 to 1 do
            foreach Form in Forms() do
                if Form <> '=' then begin
                    Row.Reset();
                    Row.ClearMarks();
                    Row.DeleteAll();
                    Row.Id := 55;
                    Row.Insert();
                    if Marked = 1 then
                        Row.Mark(true);
                    Row.Id := 0;
                    Row.SetRange("Early Bare", 7);
                    Row.MarkedOnly(true);
                    asserterror FindBare(Row, Form);
                    Judge(StrSubstNo('marked=%1 %2', Marked, Form), 'GFS Bare', Form, Marked = 0, 'Id=''0''', 'Id=''0''',
                        'Early Bare: 7');
                end;
        Observer.Verify();
    end;

    [Test]
    procedure NotFixed_MatchingRow()
    var
        Row: Record "GFS Bare";
        Form: Text;
    begin
        Clear(Observer);
        foreach Form in Forms() do
            if Form <> '=' then begin
                Row.Reset();
                Row.DeleteAll();
                Row.Id := 55;
                Row.Insert();
                Row.Id := 0;
                Row.SetRange("Early Bare", 7);
                asserterror FindBare(Row, Form);
                Judge(Form, 'GFS Bare', Form, false, '', '', '');
            end;
        Observer.Verify();
    end;

    [Test]
    procedure FindSet_EmptyTable()
    var
        Row: Record "GFS Bare";
    begin
        Clear(Observer);
        Row.DeleteAll();
        Commit();
        Row.SetRange("Early Bare", 7);
        asserterror Row.FindSet();
        ObjectZero('not fixed');
        Row.SetRange(Id, 55);
        asserterror Row.FindSet();
        Check('fixed', 'DB:NothingInsideFilter', StrSubstNo(WithinTok, 'GFS Bare', Row.GetFilters()));
        Row.SetRange(Id);
        Row.MarkedOnly(true);
        asserterror Row.FindSet();
        Check('marked', 'DB:NothingInsideFilter', StrSubstNo(WithinTok, 'GFS Bare', 'Early Bare: 7'));
        Observer.Verify();
    end;

    local procedure Forms() Result: List of [Text]
    begin
        Result := '>;<;>=;<=;=>;=;+;-;First;Last'.Split(';');
    end;

    local procedure TwoCells(SetA: Boolean; SetB: Boolean; Seed: Integer)
    var
        Row: Record "GFS Key Two";
        Form: Text;
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.A := 1;
            Row.B := 1;
            Row.Insert();
        end;
        Commit(); // asserterror rolls back to here, so the row stays for every form
        foreach Form in Forms() do begin
            Clear(Row);
            Row.SetRange("Early Bare", 7);
            if SetA then
                Row.SetRange(A, 55);
            if SetB then
                Row.SetRange(B, 55);
            asserterror
                case Form of
                    'First':
                        Row.FindFirst();
                    'Last':
                        Row.FindLast();
                    else
                        Row.Find(Form);
                end;
            Judge(StrSubstNo('two %1 %2 seed=%3 %4', SetA, SetB, Seed, Form), 'GFS Key Two', Form, SetA and SetB,
                'A=''0'',B=''0''', 'A=''0'',B=''0''', Row.GetFilters());
        end;
    end;

    // SetMiddle sets B, C and D.
    local procedure FiveCells(SetA: Boolean; SetMiddle: Boolean; SetE: Boolean; Seed: Integer)
    var
        Row: Record "GFS Key Five";
        Form: Text;
        KeyText: Text;
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.A := 1;
            Row.B := 1;
            Row.C := 1;
            Row.D := 1;
            Row.E := 1;
            Row.Insert();
        end;
        Commit();
        KeyText := 'A=''0'',B=''0'',C=''0'',D=''0'',E=''0''';
        foreach Form in Forms() do begin
            Clear(Row);
            Row.SetRange("Early Bare", 7);
            if SetA then
                Row.SetRange(A, 55);
            if SetMiddle then begin
                Row.SetRange(B, 55);
                Row.SetRange(C, 55);
                Row.SetRange(D, 55);
            end;
            if SetE then
                Row.SetRange(E, 55);
            asserterror
                case Form of
                    'First':
                        Row.FindFirst();
                    'Last':
                        Row.FindLast();
                    else
                        Row.Find(Form);
                end;
            Judge(StrSubstNo('five %1 %2 %3 seed=%4 %5', SetA, SetMiddle, SetE, Seed, Form), 'GFS Key Five', Form,
                SetA and SetMiddle and SetE, KeyText, KeyText, Row.GetFilters());
        end;
    end;

    local procedure SeedSec(Seed: Integer)
    var
        Row: Record "GFS Key Sec";
    begin
        Row.DeleteAll();
        Commit();
        if Seed = 0 then
            exit;
        Row.Id := 1;
        Row.U1 := 1;
        Row.UA := 1;
        Row.UB := 1;
        Row.N := 1;
        Row.SystemId := OtherGuidTok;
        Row.Insert(false, true);
        Commit();
    end;

    // With a seeded row the system field filters take the row's own value.
    local procedure ValueCells(Spec: Text; Seed: Integer)
    var
        Row: Record "GFS Key Sec";
        Have: Record "GFS Key Sec";
        Form: Text;
        At: DateTime;
    begin
        SeedSec(Seed);
        if Seed = 1 then
            Have.FindFirst();
        At := CreateDateTime(20200101D, 0T);
        foreach Form in Forms() do begin
            Clear(Row);
            Row.SetRange("Early Bare", 7);
            case Spec of
                'U1':
                    Row.SetRange(U1, 3);
                'UA':
                    Row.SetRange(UA, 3);
                'UB':
                    Row.SetRange(UB, 3);
                'UAUB':
                    begin
                        Row.SetRange(UA, 3);
                        Row.SetRange(UB, 3);
                    end;
                'N':
                    Row.SetRange(N, 3);
                'ID':
                    Row.SetRange(SystemId, GuidTok);
                'SC':
                    if Seed = 1 then
                        Row.SetRange(SystemCreatedAt, Have.SystemCreatedAt)
                    else
                        Row.SetRange(SystemCreatedAt, At);
                'SB':
                    if Seed = 1 then
                        Row.SetRange(SystemCreatedBy, Have.SystemCreatedBy)
                    else
                        Row.SetRange(SystemCreatedBy, GuidTok);
                'SM':
                    if Seed = 1 then
                        Row.SetRange(SystemModifiedAt, Have.SystemModifiedAt)
                    else
                        Row.SetRange(SystemModifiedAt, At);
                'SMB':
                    if Seed = 1 then
                        Row.SetRange(SystemModifiedBy, Have.SystemModifiedBy)
                    else
                        Row.SetRange(SystemModifiedBy, GuidTok);
                'RV':
                    if Seed = 1 then
                        Row.SetRange(SystemRowVersion, Have.SystemRowVersion)
                    else
                        Row.SetRange(SystemRowVersion, 12345);
            end;
            asserterror FindSec(Row, Form);
            Judge(StrSubstNo('%1 seed=%2 %3', Spec, Seed, Form), 'GFS Key Sec', Form, Spec = 'ID', 'Id=''0''', 'Id=''0''',
                Row.GetFilters());
        end;
    end;

    // KV is one value on every field of the current key. The plain key text lists the current key, then the primary key.
    local procedure OrderCells(CurKey: Text; IsAscending: Boolean; Spec: Text; Seed: Integer)
    var
        Row: Record "GFS Key Sec";
        Form: Text;
        KeyText: Text;
        Fixed: Boolean;
    begin
        SeedSec(Seed);
        case CurKey of
            'n':
                KeyText := 'N=''0'',Id=''0''';
            'u1':
                KeyText := 'U1=''0'',Id=''0''';
            'u2':
                KeyText := 'UA=''0'',UB=''0'',Id=''0''';
            else
                KeyText := 'Id=''0''';
        end;
        Fixed := (Spec in ['PK', 'ID', 'PKKV']) or ((Spec = 'KV') and (CurKey in ['unset', 'pk']));
        foreach Form in Forms() do begin
            Clear(Row);
            case CurKey of
                'pk':
                    Row.SetCurrentKey(Id);
                'n':
                    Row.SetCurrentKey(N);
                'u1':
                    Row.SetCurrentKey(U1);
                'u2':
                    Row.SetCurrentKey(UA, UB);
            end;
            Row.Ascending(IsAscending);
            Row.SetRange("Early Bare", 7);
            if Spec in ['KV', 'PKKV'] then
                case CurKey of
                    'n':
                        Row.SetRange(N, 3);
                    'u1':
                        Row.SetRange(U1, 3);
                    'u2':
                        begin
                            Row.SetRange(UA, 3);
                            Row.SetRange(UB, 3);
                        end;
                    else
                        Row.SetRange(Id, 55);
                end;
            if Spec in ['PK', 'PKKV'] then
                Row.SetRange(Id, 55);
            if Spec = 'ID' then
                Row.SetRange(SystemId, GuidTok);
            asserterror FindSec(Row, Form);
            Judge(StrSubstNo('%1 asc=%2 %3 seed=%4 %5', CurKey, IsAscending, Spec, Seed, Form), 'GFS Key Sec', Form, Fixed,
                KeyText, 'Id=''0''', Row.GetFilters());
        end;
    end;

    local procedure IntegerCells(Way: Text; Seed: Integer)
    var
        Row: Record "GFS Bare";
        Form: Text;
    begin
        Row.Reset();
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.Id := 1;
            Row.Insert();
        end;
        Commit();
        foreach Form in Forms() do begin
            Clear(Row);
            Row.SetRange("Early Bare", 7);
            case Way of
                'sr1':
                    Row.SetRange(Id, 55);
                'sr2':
                    Row.SetRange(Id, 55, 55);
                'eq':
                    Row.SetFilter(Id, '=55');
                'plain':
                    Row.SetFilter(Id, '55');
                'range':
                    Row.SetFilter(Id, '55..55');
                'or':
                    Row.SetFilter(Id, '55|55');
                'ph':
                    Row.SetFilter(Id, '%1', 55);
                'or3':
                    Row.SetFilter(Id, '55|55|55');
                'or4':
                    Row.SetFilter(Id, '55|55|55|55');
                'rv':
                    Row.SetFilter(Id, '55..55|55');
                'vr':
                    Row.SetFilter(Id, '55|55..55');
                'eqmix':
                    Row.SetFilter(Id, '55|=55|55');
                'ph3':
                    Row.SetFilter(Id, '%1|%2|%3', 55, 55, 55);
                'vw':
                    Row.SetFilter(Id, '55|66');
                'vvw':
                    Row.SetFilter(Id, '55|55|66');
                'wvv':
                    Row.SetFilter(Id, '66|55|55');
            end;
            asserterror FindBare(Row, Form);
            Judge(StrSubstNo('int %1 seed=%2 %3', Way, Seed, Form), 'GFS Bare', Form, FixesOne(Way), 'Id=''0''', 'Id=''0''',
                Row.GetFilters());
        end;
    end;

    // A range alone does not fix one record, nor do two different values. A range beside a single value does.
    local procedure FixesOne(Way: Text): Boolean
    begin
        exit(not (Way in ['range', 'vw', 'vvw', 'wvv']));
    end;

    local procedure CodeCells(Way: Text; Seed: Integer)
    var
        Row: Record "GFS Key Code";
        Form: Text;
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.A := 'ZZ';
            Row.Insert();
        end;
        Commit();
        foreach Form in Forms() do begin
            Clear(Row);
            Row.SetRange("Early Bare", 7);
            case Way of
                'sr1':
                    Row.SetRange(A, 'AB');
                'sr2':
                    Row.SetRange(A, 'AB', 'AB');
                'eq':
                    Row.SetFilter(A, '=AB');
                'plain':
                    Row.SetFilter(A, 'AB');
                'range':
                    Row.SetFilter(A, 'AB..AB');
                'or':
                    Row.SetFilter(A, 'AB|AB');
                'ph':
                    Row.SetFilter(A, '%1', 'AB');
                'at':
                    Row.SetFilter(A, '@AB');
                'or3':
                    Row.SetFilter(A, 'AB|AB|AB');
                'or4':
                    Row.SetFilter(A, 'AB|AB|AB|AB');
                'rv':
                    Row.SetFilter(A, 'AB..AB|AB');
                'vr':
                    Row.SetFilter(A, 'AB|AB..AB');
                'eqmix':
                    Row.SetFilter(A, 'AB|=AB|ab');
                'ph3':
                    Row.SetFilter(A, '%1|%2|%3', 'AB', 'AB', 'AB');
                'vw':
                    Row.SetFilter(A, 'AB|CD');
                'vvw':
                    Row.SetFilter(A, 'AB|AB|CD');
                'wvv':
                    Row.SetFilter(A, 'CD|AB|AB');
            end;
            asserterror
                case Form of
                    'First':
                        Row.FindFirst();
                    'Last':
                        Row.FindLast();
                    else
                        Row.Find(Form);
                end;
            // '=' with '@AB' is not asserted: it raised the ID 0 error in a fresh test and the key error here.
            if Way = 'at' then begin
                if Form <> '=' then
                    ObjectZero(StrSubstNo('code at seed=%1 %2', Seed, Form));
            end else
                Judge(StrSubstNo('code %1 seed=%2 %3', Way, Seed, Form), 'GFS Key Code', Form, FixesOne(Way), 'A=''''',
                    'A=''''', Row.GetFilters());
        end;
    end;

    local procedure GuidCells(Way: Text; Seed: Integer)
    var
        Row: Record "GFS Key Sec";
        Form: Text;
    begin
        SeedSec(Seed);
        foreach Form in Forms() do begin
            Clear(Row);
            Row.SetRange("Early Bare", 7);
            case Way of
                'sr1':
                    Row.SetRange(SystemId, GuidTok);
                'sr2':
                    Row.SetRange(SystemId, GuidTok, GuidTok);
                'eq':
                    Row.SetFilter(SystemId, '=' + GuidTok);
                'plain':
                    Row.SetFilter(SystemId, GuidTok);
                'range':
                    Row.SetFilter(SystemId, GuidTok + '..' + GuidTok);
                'or':
                    Row.SetFilter(SystemId, GuidTok + '|' + GuidTok);
                'ph':
                    Row.SetFilter(SystemId, '%1', GuidTok);
                'or3':
                    Row.SetFilter(SystemId, GuidTok + '|' + GuidTok + '|' + GuidTok);
                'or4':
                    Row.SetFilter(SystemId, GuidTok + '|' + GuidTok + '|' + GuidTok + '|' + GuidTok);
                'rv':
                    Row.SetFilter(SystemId, GuidTok + '..' + GuidTok + '|' + GuidTok);
                'vr':
                    Row.SetFilter(SystemId, GuidTok + '|' + GuidTok + '..' + GuidTok);
                'eqmix':
                    Row.SetFilter(SystemId, GuidTok + '|=' + GuidTok + '|' + LowerCase(GuidTok));
                'ph3':
                    Row.SetFilter(SystemId, '%1|%2|%3', GuidTok, GuidTok, GuidTok);
                'vw':
                    Row.SetFilter(SystemId, GuidTok + '|' + ThirdGuidTok);
                'vvw':
                    Row.SetFilter(SystemId, GuidTok + '|' + GuidTok + '|' + ThirdGuidTok);
                'wvv':
                    Row.SetFilter(SystemId, ThirdGuidTok + '|' + GuidTok + '|' + GuidTok);
            end;
            asserterror FindSec(Row, Form);
            Judge(StrSubstNo('guid %1 seed=%2 %3', Way, Seed, Form), 'GFS Key Sec', Form, FixesOne(Way), 'Id=''0''',
                'Id=''0''', Row.GetFilters());
        end;
    end;

    local procedure FindBare(var Row: Record "GFS Bare"; Form: Text)
    begin
        case Form of
            'First':
                Row.FindFirst();
            'Last':
                Row.FindLast();
            else
                Row.Find(Form);
        end;
    end;

    local procedure FindSec(var Row: Record "GFS Key Sec"; Form: Text)
    begin
        case Form of
            'First':
                Row.FindFirst();
            'Last':
                Row.FindLast();
            else
                Row.Find(Form);
        end;
    end;

    // '=' always answers with the key. A filter that does not fix one record raises the ID 0 error for every other form.
    local procedure Judge(Name: Text; TableName: Text; Form: Text; Fixed: Boolean; KeyText: Text; PrimaryKeyText: Text; Filters: Text)
    begin
        case true of
            Form = '=':
                Check(Name, 'DB:RecordNotFound', StrSubstNo(NotExistTok, TableName, KeyTextOr(KeyText)));
            not Fixed:
                ObjectZero(Name);
            Form in ['>=', '<=']:
                Check(Name, 'DB:RecordNotFound', StrSubstNo(NotExistTok, TableName, KeyText));
            Form in ['+', '-', 'First', 'Last']:
                Check(Name, 'DB:NothingInsideFilter', StrSubstNo(WithinTok, TableName, Filters.Replace('Marked: Yes, ', '')));
            else
                Check(Name, 'DB:RecordNotFound', StrSubstNo(DirectionTok, TableName, Form, PrimaryKeyText));
        end;
    end;

    local procedure KeyTextOr(KeyText: Text): Text
    begin
        if KeyText = '' then
            exit('Id=''0''');
        exit(KeyText);
    end;

    local procedure ObjectZero(Name: Text)
    begin
        Observer.Observe(Name + ' code', GetLastErrorCode());
        Observer.Observe(Name + ' names the ID 0', Format(StrPos(GetLastErrorText(), 'the Table object with the ID 0') > 0));
        Observer.Expect(Name + ' code', 'AL:MetadataNotFound');
        Observer.Expect(Name + ' names the ID 0', 'Yes');
    end;

    local procedure Check(Name: Text; Code: Text; Message: Text)
    begin
        Observer.Observe(Name + ' code', GetLastErrorCode());
        Observer.Observe(Name + ' error', GetLastErrorText());
        Observer.Expect(Name + ' code', Code);
        Observer.Expect(Name + ' error', Message);
    end;
}
