// Find with a filter on a FlowField without a CalcFormula ("Early Bare"), continued from "GFS Key Find Form Tests":
// which fields the key text lists for a sort on composite keys, equal alternatives on a Guid and a two-field primary
// key, a row that matches one of two values, and FindSet over a row.
// The key text of '=', '>=' and '<=' lists the fields of the first declared key that starts with the sort fields
// (else the sort fields), then the primary key fields not yet listed. '>', '<' and '=>' list the primary key only.
// Fixtures used: Probe Observer (codeunit 69160) and the tables of FilterOrderCurrentKeyObjects.al.
// Not measured: a filter group other than 0, a RecordRef, a temporary record.
codeunit 88906 "GFS Key Find Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        GuidTok: Label '{7E57C0DE-0000-4000-8000-00000000A0A0}', Locked = true;
        OtherGuidTok: Label '{7E57C0DE-0000-4000-8000-00000000B0B0}', Locked = true;
        SeedGuidTok: Label '{11111111-0000-4000-8000-000000000001}', Locked = true;
        ZeroGuidKeyTok: Label 'A=''{00000000-0000-0000-0000-000000000000}''', Locked = true;
        WithinTok: Label 'There is no %1 within the filter.\\Filters: %2', Locked = true;
        NotExistTok: Label 'The %1 does not exist. Identification fields and values: %2', Locked = true;
        DirectionTok: Label 'The %1 does not exist. %2\\Identification fields and values:\\%3', Locked = true;

    [Test]
    procedure CurrentKey_TwoFieldKey()
    var
        Cur: Text;
        KeyText: Text;
        Spec: Text;
        Asc: Integer;
        Seed: Integer;
    begin
        // key (A, B): SetCurrentKey(A), (A, B), (B), (B, A). KV is one value on the sort fields.
        Clear(Observer);
        foreach Cur in 'A,AB,B,BA'.Split(',') do begin
            case Cur of
                'A', 'AB':
                    KeyText := KeyOf('A,B,Id');
                'B':
                    KeyText := KeyOf('B,Id');
                'BA':
                    KeyText := KeyOf('B,A,Id');
            end;
            for Asc := 0 to 1 do
                foreach Spec in 'none,KV,PK'.Split(',') do
                    for Seed := 0 to 1 do
                        ABCells(Cur, Asc = 1, Spec, Seed, KeyText);
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CurrentKey_ThreeFieldKey()
    var
        Cur: Text;
        KeyText: Text;
        Spec: Text;
        Asc: Integer;
        Seed: Integer;
    begin
        // key (A, B, C): one, two and three fields named, also not from the start of the key.
        Clear(Observer);
        foreach Cur in 'A,AB,ABC,B,C,BC,AC,BA,CBA'.Split(',') do begin
            case Cur of
                'A', 'AB', 'ABC':
                    KeyText := KeyOf('A,B,C,Id');
                'B':
                    KeyText := KeyOf('B,Id');
                'C':
                    KeyText := KeyOf('C,Id');
                'BC':
                    KeyText := KeyOf('B,C,Id');
                'AC':
                    KeyText := KeyOf('A,C,Id');
                'BA':
                    KeyText := KeyOf('B,A,Id');
                'CBA':
                    KeyText := KeyOf('C,B,A,Id');
            end;
            for Asc := 0 to 1 do
                foreach Spec in 'none,PK'.Split(',') do
                    for Seed := 0 to 1 do
                        ABCCells(Cur, Asc = 1, Spec = 'PK', Seed, KeyText);
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CurrentKey_SharesPrimaryKeyFieldAtEnd()
    var
        Cur: Text;
        KeyText: Text;
        Spec: Text;
        Asc: Integer;
        Seed: Integer;
    begin
        // primary key (P, Q), key (A, P)
        Clear(Observer);
        foreach Cur in 'A,AP,P,Q,PA,AQ'.Split(',') do begin
            case Cur of
                'A', 'AP':
                    KeyText := KeyOf('A,P,Q');
                'P':
                    KeyText := KeyOf('P,Q');
                'Q':
                    KeyText := KeyOf('Q,P');
                'PA':
                    KeyText := KeyOf('P,A,Q');
                'AQ':
                    KeyText := KeyOf('A,Q,P');
            end;
            for Asc := 0 to 1 do
                foreach Spec in 'none,PK'.Split(',') do
                    for Seed := 0 to 1 do
                        APCells(Cur, Asc = 1, Spec = 'PK', Seed, KeyText);
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CurrentKey_SharesPrimaryKeyFieldAtStart()
    var
        Cur: Text;
        KeyText: Text;
        Spec: Text;
        Asc: Integer;
        Seed: Integer;
    begin
        // primary key (P, Q), key (Q, A)
        Clear(Observer);
        foreach Cur in 'Q,QA,A,P,QP,AQ'.Split(',') do begin
            case Cur of
                'Q', 'QA':
                    KeyText := KeyOf('Q,A,P');
                'A':
                    KeyText := KeyOf('A,P,Q');
                'P':
                    KeyText := KeyOf('P,Q');
                'QP':
                    KeyText := KeyOf('Q,P');
                'AQ':
                    KeyText := KeyOf('A,Q,P');
            end;
            for Asc := 0 to 1 do
                foreach Spec in 'none,PK'.Split(',') do
                    for Seed := 0 to 1 do
                        QACells(Cur, Asc = 1, Spec = 'PK', Seed, KeyText);
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CurrentKey_TwoKeysWithTheSameStart()
    var
        Cur: Text;
        KeyText: Text;
        Spec: Text;
        Asc: Integer;
        Seed: Integer;
    begin
        // keys (A, C) then (A, B)
        Clear(Observer);
        foreach Cur in 'A,AB,AC'.Split(',') do begin
            if Cur = 'AB' then
                KeyText := KeyOf('A,B,Id')
            else
                KeyText := KeyOf('A,C,Id');
            for Asc := 0 to 1 do
                foreach Spec in 'none,PK'.Split(',') do
                    for Seed := 0 to 1 do
                        TwoKeyCells(Cur, Asc = 1, Spec = 'PK', Seed, KeyText);
        end;
        Observer.Verify();
    end;

    [Test]
    procedure CurrentKey_LongerKeyDeclaredBeforeExactKey()
    var
        Cur: Text;
        Spec: Text;
        Asc: Integer;
        Seed: Integer;
    begin
        // keys (A, B) then (A): SetCurrentKey(A) takes (A, B).
        Clear(Observer);
        foreach Cur in 'A,AB'.Split(',') do
            for Asc := 0 to 1 do
                foreach Spec in 'none,PK'.Split(',') do
                    for Seed := 0 to 1 do
                        ExactCells(Cur, Asc = 1, Spec = 'PK', Seed, KeyOf('A,B,Id'));
        Observer.Verify();
    end;

    [Test]
    procedure EqualAlternatives_GuidKey()
    var
        Way: Text;
        Seed: Integer;
    begin
        Clear(Observer);
        foreach Way in 'sr,or2,or3,or4,rv,vr,eqmix,ph3,vw,vvw,wvv'.Split(',') do
            for Seed := 0 to 1 do
                GuidKeyCells(Way, Seed);
        Observer.Verify();
    end;

    // Every primary key field needs one value: alternatives on both do it, a missing or a two-value field does not.
    [Test]
    procedure EqualAlternatives_CompositeKey()
    var
        Row: Record "GFS Cur AP";
        Way: Text;
        Form: Text;
        Seed: Integer;
    begin
        Clear(Observer);
        foreach Way in 'both,onlyP,Qdiff'.Split(',') do
            for Seed := 0 to 1 do begin
                SeedAP(Seed);
                foreach Form in Forms() do begin
                    Clear(Row);
                    Row.SetRange("Early Bare", 7);
                    Row.SetFilter(P, '55|55|55');
                    case Way of
                        'both':
                            Row.SetFilter(Q, '55|55');
                        'Qdiff':
                            Row.SetFilter(Q, '55|66');
                    end;
                    asserterror FindAP(Row, Form);
                    Judge(StrSubstNo('%1 seed=%2 %3', Way, Seed, Form), 'GFS Cur AP', Form, Way = 'both', KeyOf('P,Q'),
                        KeyOf('P,Q'), Row.GetFilters());
                end;
            end;
        Observer.Verify();
    end;

    [Test]
    procedure TwoValues_RowMatchesTheSecond()
    var
        Row: Record "GFS Bare";
        Form: Text;
    begin
        Clear(Observer);
        Row.DeleteAll();
        Row.Id := 66;
        Row.Insert();
        Commit();
        foreach Form in Forms() do begin
            Clear(Row);
            Row.SetRange("Early Bare", 7);
            Row.SetFilter(Id, '55|66');
            asserterror
                case Form of
                    'First':
                        Row.FindFirst();
                    'Last':
                        Row.FindLast();
                    else
                        Row.Find(Form);
                end;
            Judge(Form, 'GFS Bare', Form, false, 'Id=''0''', 'Id=''0''', Row.GetFilters());
        end;
        Observer.Verify();
    end;

    // FindSet over a row that the key filter leaves out.
    [Test]
    procedure FindSet_RowOutsideTheFilter()
    var
        Row: Record "GFS Cur Guid";
    begin
        Clear(Observer);
        SeedGuid(1);
        Row.SetRange("Early Bare", 7);
        Row.SetFilter(A, GuidTok + '|' + GuidTok + '|' + GuidTok);
        asserterror Row.FindSet();
        Check('equal', 'DB:NothingInsideFilter', StrSubstNo(WithinTok, 'GFS Cur Guid', Row.GetFilters()));
        Row.SetFilter(A, GuidTok + '|' + OtherGuidTok);
        asserterror Row.FindSet();
        ObjectZero('two values');
        Observer.Verify();
    end;

    local procedure Forms() Result: List of [Text]
    begin
        Result := '>;<;>=;<=;=>;=;+;-;First;Last'.Split(';');
    end;

    // 'A,Id' -> A='0',Id='0'
    local procedure KeyOf(Fields: Text) Result: Text
    var
        Name: Text;
    begin
        foreach Name in Fields.Split(',') do begin
            if Result <> '' then
                Result += ',';
            Result += Name + '=''0''';
        end;
    end;

    local procedure ABCells(Cur: Text; IsAscending: Boolean; Spec: Text; Seed: Integer; KeyText: Text)
    var
        Row: Record "GFS Cur AB";
        Form: Text;
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.Id := 1;
            Row.A := 1;
            Row.B := 1;
            Row.Insert();
        end;
        Commit(); // asserterror rolls back to here, so the row stays for every form
        foreach Form in Forms() do begin
            Clear(Row);
            case Cur of
                'A':
                    Row.SetCurrentKey(A);
                'AB':
                    Row.SetCurrentKey(A, B);
                'B':
                    Row.SetCurrentKey(B);
                'BA':
                    Row.SetCurrentKey(B, A);
            end;
            Row.Ascending(IsAscending);
            Row.SetRange("Early Bare", 7);
            if Spec = 'KV' then
                case Cur of
                    'A':
                        Row.SetRange(A, 55);
                    'B':
                        Row.SetRange(B, 55);
                    else begin
                        Row.SetRange(A, 55);
                        Row.SetRange(B, 55);
                    end;
                end;
            if Spec = 'PK' then
                Row.SetRange(Id, 55);
            asserterror
                case Form of
                    'First':
                        Row.FindFirst();
                    'Last':
                        Row.FindLast();
                    else
                        Row.Find(Form);
                end;
            Judge(StrSubstNo('%1 asc=%2 %3 seed=%4 %5', Cur, IsAscending, Spec, Seed, Form), 'GFS Cur AB', Form,
                Spec = 'PK', KeyText, KeyOf('Id'), Row.GetFilters());
        end;
    end;

    local procedure ABCCells(Cur: Text; IsAscending: Boolean; Fixed: Boolean; Seed: Integer; KeyText: Text)
    var
        Row: Record "GFS Cur ABC";
        Form: Text;
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.Id := 1;
            Row.A := 1;
            Row.B := 1;
            Row.C := 1;
            Row.Insert();
        end;
        Commit();
        foreach Form in Forms() do begin
            Clear(Row);
            case Cur of
                'A':
                    Row.SetCurrentKey(A);
                'AB':
                    Row.SetCurrentKey(A, B);
                'ABC':
                    Row.SetCurrentKey(A, B, C);
                'B':
                    Row.SetCurrentKey(B);
                'C':
                    Row.SetCurrentKey(C);
                'BC':
                    Row.SetCurrentKey(B, C);
                'AC':
                    Row.SetCurrentKey(A, C);
                'BA':
                    Row.SetCurrentKey(B, A);
                'CBA':
                    Row.SetCurrentKey(C, B, A);
            end;
            Row.Ascending(IsAscending);
            Row.SetRange("Early Bare", 7);
            if Fixed then
                Row.SetRange(Id, 55);
            asserterror
                case Form of
                    'First':
                        Row.FindFirst();
                    'Last':
                        Row.FindLast();
                    else
                        Row.Find(Form);
                end;
            Judge(StrSubstNo('%1 asc=%2 pk=%3 seed=%4 %5', Cur, IsAscending, Fixed, Seed, Form), 'GFS Cur ABC', Form,
                Fixed, KeyText, KeyOf('Id'), Row.GetFilters());
        end;
    end;

    local procedure SeedAP(Seed: Integer)
    var
        Row: Record "GFS Cur AP";
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.P := 1;
            Row.Q := 1;
            Row.A := 1;
            Row.Insert();
        end;
        Commit();
    end;

    local procedure APCells(Cur: Text; IsAscending: Boolean; Fixed: Boolean; Seed: Integer; KeyText: Text)
    var
        Row: Record "GFS Cur AP";
        Form: Text;
    begin
        SeedAP(Seed);
        foreach Form in Forms() do begin
            Clear(Row);
            case Cur of
                'A':
                    Row.SetCurrentKey(A);
                'AP':
                    Row.SetCurrentKey(A, P);
                'P':
                    Row.SetCurrentKey(P);
                'Q':
                    Row.SetCurrentKey(Q);
                'PA':
                    Row.SetCurrentKey(P, A);
                'AQ':
                    Row.SetCurrentKey(A, Q);
            end;
            Row.Ascending(IsAscending);
            Row.SetRange("Early Bare", 7);
            if Fixed then begin
                Row.SetRange(P, 55);
                Row.SetRange(Q, 55);
            end;
            asserterror FindAP(Row, Form);
            Judge(StrSubstNo('%1 asc=%2 pk=%3 seed=%4 %5', Cur, IsAscending, Fixed, Seed, Form), 'GFS Cur AP', Form,
                Fixed, KeyText, KeyOf('P,Q'), Row.GetFilters());
        end;
    end;

    local procedure QACells(Cur: Text; IsAscending: Boolean; Fixed: Boolean; Seed: Integer; KeyText: Text)
    var
        Row: Record "GFS Cur QA";
        Form: Text;
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.P := 1;
            Row.Q := 1;
            Row.A := 1;
            Row.Insert();
        end;
        Commit();
        foreach Form in Forms() do begin
            Clear(Row);
            case Cur of
                'Q':
                    Row.SetCurrentKey(Q);
                'QA':
                    Row.SetCurrentKey(Q, A);
                'A':
                    Row.SetCurrentKey(A);
                'P':
                    Row.SetCurrentKey(P);
                'QP':
                    Row.SetCurrentKey(Q, P);
                'AQ':
                    Row.SetCurrentKey(A, Q);
            end;
            Row.Ascending(IsAscending);
            Row.SetRange("Early Bare", 7);
            if Fixed then begin
                Row.SetRange(P, 55);
                Row.SetRange(Q, 55);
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
            Judge(StrSubstNo('%1 asc=%2 pk=%3 seed=%4 %5', Cur, IsAscending, Fixed, Seed, Form), 'GFS Cur QA', Form,
                Fixed, KeyText, KeyOf('P,Q'), Row.GetFilters());
        end;
    end;

    local procedure TwoKeyCells(Cur: Text; IsAscending: Boolean; Fixed: Boolean; Seed: Integer; KeyText: Text)
    var
        Row: Record "GFS Cur Two";
        Form: Text;
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.Id := 1;
            Row.Insert();
        end;
        Commit();
        foreach Form in Forms() do begin
            Clear(Row);
            case Cur of
                'A':
                    Row.SetCurrentKey(A);
                'AB':
                    Row.SetCurrentKey(A, B);
                'AC':
                    Row.SetCurrentKey(A, C);
            end;
            Row.Ascending(IsAscending);
            Row.SetRange("Early Bare", 7);
            if Fixed then
                Row.SetRange(Id, 55);
            asserterror
                case Form of
                    'First':
                        Row.FindFirst();
                    'Last':
                        Row.FindLast();
                    else
                        Row.Find(Form);
                end;
            Judge(StrSubstNo('%1 asc=%2 pk=%3 seed=%4 %5', Cur, IsAscending, Fixed, Seed, Form), 'GFS Cur Two', Form,
                Fixed, KeyText, KeyOf('Id'), Row.GetFilters());
        end;
    end;

    local procedure ExactCells(Cur: Text; IsAscending: Boolean; Fixed: Boolean; Seed: Integer; KeyText: Text)
    var
        Row: Record "GFS Cur Exact";
        Form: Text;
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.Id := 1;
            Row.Insert();
        end;
        Commit();
        foreach Form in Forms() do begin
            Clear(Row);
            if Cur = 'A' then
                Row.SetCurrentKey(A)
            else
                Row.SetCurrentKey(A, B);
            Row.Ascending(IsAscending);
            Row.SetRange("Early Bare", 7);
            if Fixed then
                Row.SetRange(Id, 55);
            asserterror
                case Form of
                    'First':
                        Row.FindFirst();
                    'Last':
                        Row.FindLast();
                    else
                        Row.Find(Form);
                end;
            Judge(StrSubstNo('%1 asc=%2 pk=%3 seed=%4 %5', Cur, IsAscending, Fixed, Seed, Form), 'GFS Cur Exact', Form,
                Fixed, KeyText, KeyOf('Id'), Row.GetFilters());
        end;
    end;

    local procedure SeedGuid(Seed: Integer)
    var
        Row: Record "GFS Cur Guid";
    begin
        Row.DeleteAll();
        if Seed = 1 then begin
            Row.A := SeedGuidTok;
            Row.Insert();
        end;
        Commit();
    end;

    local procedure GuidKeyCells(Way: Text; Seed: Integer)
    var
        Row: Record "GFS Cur Guid";
        Form: Text;
    begin
        SeedGuid(Seed);
        foreach Form in Forms() do begin
            Clear(Row);
            Row.SetRange("Early Bare", 7);
            case Way of
                'sr':
                    Row.SetRange(A, GuidTok);
                'or2':
                    Row.SetFilter(A, GuidTok + '|' + GuidTok);
                'or3':
                    Row.SetFilter(A, GuidTok + '|' + GuidTok + '|' + GuidTok);
                'or4':
                    Row.SetFilter(A, GuidTok + '|' + GuidTok + '|' + GuidTok + '|' + GuidTok);
                'rv':
                    Row.SetFilter(A, GuidTok + '..' + GuidTok + '|' + GuidTok);
                'vr':
                    Row.SetFilter(A, GuidTok + '|' + GuidTok + '..' + GuidTok);
                'eqmix':
                    Row.SetFilter(A, GuidTok + '|=' + GuidTok + '|' + LowerCase(GuidTok));
                'ph3':
                    Row.SetFilter(A, '%1|%2|%3', GuidTok, GuidTok, GuidTok);
                'vw':
                    Row.SetFilter(A, GuidTok + '|' + OtherGuidTok);
                'vvw':
                    Row.SetFilter(A, GuidTok + '|' + GuidTok + '|' + OtherGuidTok);
                'wvv':
                    Row.SetFilter(A, OtherGuidTok + '|' + GuidTok + '|' + GuidTok);
            end;
            asserterror FindGuid(Row, Form);
            Judge(StrSubstNo('%1 seed=%2 %3', Way, Seed, Form), 'GFS Cur Guid', Form, not (Way in ['vw', 'vvw', 'wvv']),
                ZeroGuidKeyTok, ZeroGuidKeyTok, Row.GetFilters());
        end;
    end;

    local procedure FindAP(var Row: Record "GFS Cur AP"; Form: Text)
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

    local procedure FindGuid(var Row: Record "GFS Cur Guid"; Form: Text)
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
                Check(Name, 'DB:RecordNotFound', StrSubstNo(NotExistTok, TableName, KeyText));
            not Fixed:
                ObjectZero(Name);
            Form in ['>=', '<=']:
                Check(Name, 'DB:RecordNotFound', StrSubstNo(NotExistTok, TableName, KeyText));
            Form in ['+', '-', 'First', 'Last']:
                Check(Name, 'DB:NothingInsideFilter', StrSubstNo(WithinTok, TableName, Filters));
            else
                Check(Name, 'DB:RecordNotFound', StrSubstNo(DirectionTok, TableName, Form, PrimaryKeyText));
        end;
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
