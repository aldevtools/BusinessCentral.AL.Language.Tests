// Every Find form with a filter on a FlowField without a CalcFormula, and filter lists on a Base Application table that this
// app extends. Fixtures used: Probe Observer (codeunit 69160); "GFS Bare" and "GFS Line" (FilterOrderSystemFieldObjects.al).
tableextension 88904 "GFS Resource Group" extends "Resource Group"
{
    fields
    {
        field(88904; "GFS Stored"; Code[10]) { DataClassification = SystemMetadata; }
        field(88905; "GFS Filter"; Integer) { FieldClass = FlowFilter; }
        field(88906; "GFS Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("GFS Line" where(Day = field("GFS Filter")));
        }
        field(88907; "GFS Bare"; Integer) { FieldClass = FlowField; }
    }
}

codeunit 88904 "GFS Bare Find Form Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        GuidTok: Label '{7E57C0DE-0000-4000-8000-00000000A0A0}', Locked = true;
        WithinTok: Label 'There is no %1 within the filter.\\Filters: %2', Locked = true;
        NotExistTok: Label 'The %1 does not exist. Identification fields and values: %2', Locked = true;
        DirectionTok: Label 'The %1 does not exist. %2\\Identification fields and values:\\%3', Locked = true;

    // The error about the Table object with ID 0: every form but '=', on an empty table and on one row, from Id 0 and 100.
    [Test]
    procedure BareFind_ObjectZero()
    begin
        Clear(Observer);
        BareCells('EB', false, '');
        BareCells('EB,FF', false, '');
        BareCells('EB,FL', false, '');
        BareCells('EB,FF,FL', false, '');
        BareCells('LB,FF,FL', false, '');
        Observer.Verify();
    end;

    // A filter on a stored field, a primary key range or exclusion, or a SystemId exclusion does not change that.
    [Test]
    procedure BareFind_ObjectZero_OtherFilters()
    begin
        Clear(Observer);
        BareCells('EB,ST', false, '');
        BareCells('LB,FL,ST,FF', false, '');
        BareCells('EB,PKR', false, '');
        BareCells('EB,PKN', false, '');
        BareCells('EB,IDN', false, '');
        Observer.Verify();
    end;

    // One value on the primary key or on SystemId: the ordinary errors.
    [Test]
    procedure BareFind_SingleRecordFilter()
    begin
        Clear(Observer);
        BareCells('EB,PK', false, 'Id: 55, Early Bare: 7');
        BareCells('EB,ST,PK,FF', false, 'Id: 55, Stored Code: S, Day Filter: 1, Early Bare: 7');
#if BC29PLUS
        BareCells('EB,ID', false, 'System ID: ' + GuidTok + ', Early Bare: 7');
#else
        BareCells('EB,ID', false, 'Early Bare: 7, System ID: ' + GuidTok);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure BareFind_MarkedOnly()
    begin
        Clear(Observer);
        BareCells('EB', true, 'Early Bare: 7');
        BareCells('EB,FF', true, 'Day Filter: 1, Early Bare: 7');
        BareCells('EB,FL', true, 'Early Bare: 7, Total: 0');
        BareCells('EB,FF,FL', true, 'Day Filter: 1, Early Bare: 7, Total: 0');
        BareCells('LB,FF,FL', true, 'Day Filter: 1, Total: 0, Late Bare: 8');
        Observer.Verify();
    end;

    [Test]
    procedure ExtendedTable_FieldClassOrder()
    begin
        Clear(Observer);
        AllClasses('BD,BC,BR,BS,ES,EF,EC,ID', false, false);
        AllClasses('ID,EC,EF,ES,BS,BR,BC,BD', false, false);
        AllClasses('ID,EC,EF,ES,BS,BR,BC,BD', true, false);
        AllClasses('ID,EC,EF,ES,BS,BR,BC,BD', true, true);
        Extended('EC,EF,BS', false, false, 'Name: N, GFS Filter: 1, GFS Count: 2',
            'Name=FILTER(N),GFS Filter=FILTER(1),GFS Count=FILTER(2)', 'Field2=1(N),Field88905=1(1),Field88906=1(2)');
        Extended('BC,BD,ES', false, false, 'GFS Stored: S, Date Filter: 01/01/26, Capacity: 3',
            'GFS Stored=FILTER(S),Date Filter=FILTER(2026-01-01),Capacity=FILTER(3)', 'Field88904=1(S),Field22=1(2026-01-01),Field23=1(3)');
        Observer.Verify();
    end;

    // The formula-less FlowField of the extension: with the SystemId value the ordinary errors, without it the ID 0 error.
    [Test]
    procedure ExtendedTable_BareFlowField()
    begin
        Clear(Observer);
        AllAndBare(false, false);
        AllAndBare(true, true);
        Extended('EB,EF,BD,BC', true, false, 'Date Filter: 01/01/26, GFS Filter: 1, Capacity: 3, GFS Bare: 7',
            'Date Filter=FILTER(2026-01-01),GFS Filter=FILTER(1),Capacity=FILTER(3),GFS Bare=FILTER(7)',
            'Field22=1(2026-01-01),Field88905=1(1),Field23=1(3),Field88907=1(7)');
        Extended('EB', true, false, 'GFS Bare: 7', 'GFS Bare=FILTER(7)', 'Field88907=1(7)');
        Observer.Verify();
    end;

    local procedure BareCells(Spec: Text; Marked: Boolean; Filters: Text)
    var
        Forms: List of [Text];
        Form: Text;
    begin
        Forms := '>;<;=;=>;>=;<=;=<;=><;+;-;First'.Split(';');
        foreach Form in Forms do begin
            BareCell(Spec, Marked, Form, false, 0, Filters);
            BareCell(Spec, Marked, Form, false, 100, Filters);
            BareCell(Spec, Marked, Form, true, 0, Filters);
            BareCell(Spec, Marked, Form, true, 100, Filters);
        end;
    end;

    // An empty Filters means that every form but '=' raises the ID 0 error.
    local procedure BareCell(Spec: Text; Marked: Boolean; Form: Text; Seed: Boolean; Start: Integer; Filters: Text)
    var
        Row: Record "GFS Bare";
        Other: Record "GFS Bare";
        Token: Text;
        Name: Text;
        KeyText: Text;
    begin
        Other.DeleteAll();
        if Seed then begin
            Other.Id := 1;
            Other.Insert();
        end;
        foreach Token in Spec.Split(',') do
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
                'PK':
                    Row.SetRange(Id, 55);
                'PKR':
                    Row.SetRange(Id, 1, 100);
                'PKN':
                    Row.SetFilter(Id, '<>%1', 55);
                'ID':
                    Row.SetRange(SystemId, GuidTok);
                'IDN':
                    Row.SetFilter(SystemId, '<>%1', GuidTok);
            end;
        if Marked then
            Row.MarkedOnly(true);
        Row.Id := Start;
        Name := StrSubstNo('%1 marked=%2 %3 seed=%4 start=%5', Spec, Marked, Form, Seed, Start);
        KeyText := 'Id=''' + Format(Start) + '''';
        if Form = 'First' then
            asserterror Row.FindFirst()
        else
            asserterror Row.Find(Form);
        case true of
            Form = '=':
                Check(Name, 'DB:RecordNotFound', StrSubstNo(NotExistTok, 'GFS Bare', KeyText));
            Filters = '':
                ObjectZero(Name);
            Form in ['>=', '<=']:
                Check(Name, 'DB:RecordNotFound', StrSubstNo(NotExistTok, 'GFS Bare', KeyText));
            Form in ['+', '-', 'First']:
                Check(Name, 'DB:NothingInsideFilter', StrSubstNo(WithinTok, 'GFS Bare', Filters));
            else
                Check(Name, 'DB:RecordNotFound', StrSubstNo(DirectionTok, 'GFS Bare', Form, KeyText));
        end;
    end;

    // SystemId: last on 27.5 and 28.5, directly after the stored fields on 29.0.
    local procedure AllClasses(SetOrder: Text; Seed: Boolean; Marked: Boolean)
    begin
        Extended(SetOrder, Seed, Marked,
#if BC29PLUS
            'Name: N, GFS Stored: S, System ID: ' + GuidTok + ', Date Filter: 01/01/26, GFS Filter: 1, Capacity: 3, No. of Resources Assigned: 4, GFS Count: 2',
            'Name=FILTER(N),GFS Stored=FILTER(S),System ID=FILTER(' + GuidTok + '),Date Filter=FILTER(2026-01-01),GFS Filter=FILTER(1),Capacity=FILTER(3),No. of Resources Assigned=FILTER(4),GFS Count=FILTER(2)',
            'Field2=1(N),Field88904=1(S),Field2000000000=1(' + GuidTok + '),Field22=1(2026-01-01),Field88905=1(1),Field23=1(3),Field36=1(4),Field88906=1(2)');
#else
            'Name: N, GFS Stored: S, Date Filter: 01/01/26, GFS Filter: 1, Capacity: 3, No. of Resources Assigned: 4, GFS Count: 2, System ID: ' + GuidTok,
            'Name=FILTER(N),GFS Stored=FILTER(S),Date Filter=FILTER(2026-01-01),GFS Filter=FILTER(1),Capacity=FILTER(3),No. of Resources Assigned=FILTER(4),GFS Count=FILTER(2),System ID=FILTER(' + GuidTok + ')',
            'Field2=1(N),Field88904=1(S),Field22=1(2026-01-01),Field88905=1(1),Field23=1(3),Field36=1(4),Field88906=1(2),Field2000000000=1(' + GuidTok + ')');
#endif
    end;

    local procedure AllAndBare(Seed: Boolean; Marked: Boolean)
    begin
        Extended('ID,EB,EC,EF,ES,BS,BR,BC,BD', Seed, Marked,
#if BC29PLUS
            'Name: N, GFS Stored: S, System ID: ' + GuidTok + ', Date Filter: 01/01/26, GFS Filter: 1, Capacity: 3, No. of Resources Assigned: 4, GFS Count: 2, GFS Bare: 7',
            'Name=FILTER(N),GFS Stored=FILTER(S),System ID=FILTER(' + GuidTok + '),Date Filter=FILTER(2026-01-01),GFS Filter=FILTER(1),Capacity=FILTER(3),No. of Resources Assigned=FILTER(4),GFS Count=FILTER(2),GFS Bare=FILTER(7)',
            'Field2=1(N),Field88904=1(S),Field2000000000=1(' + GuidTok + '),Field22=1(2026-01-01),Field88905=1(1),Field23=1(3),Field36=1(4),Field88906=1(2),Field88907=1(7)');
#else
            'Name: N, GFS Stored: S, Date Filter: 01/01/26, GFS Filter: 1, Capacity: 3, No. of Resources Assigned: 4, GFS Count: 2, GFS Bare: 7, System ID: ' + GuidTok,
            'Name=FILTER(N),GFS Stored=FILTER(S),Date Filter=FILTER(2026-01-01),GFS Filter=FILTER(1),Capacity=FILTER(3),No. of Resources Assigned=FILTER(4),GFS Count=FILTER(2),GFS Bare=FILTER(7),System ID=FILTER(' + GuidTok + ')',
            'Field2=1(N),Field88904=1(S),Field22=1(2026-01-01),Field88905=1(1),Field23=1(3),Field36=1(4),Field88906=1(2),Field88907=1(7),Field2000000000=1(' + GuidTok + ')');
#endif
    end;

    local procedure Extended(SetOrder: Text; Seed: Boolean; Marked: Boolean; Filters: Text; Names: Text; Numbers: Text)
    var
        Row: Record "Resource Group";
        Forms: List of [Text];
        Form: Text;
        Token: Text;
        Name: Text;
        Shown: Text;
        ObjectZeroCase: Boolean;
    begin
        Row.DeleteAll();
        if Seed then begin
            Row."No." := 'R1';
            Row.Insert();
            Row.Init();
            Row."No." := '';
        end;
        foreach Token in SetOrder.Split(',') do
            case Token of
                'BD':
                    Row.SetRange("Date Filter", 20260101D);
                'BC':
                    Row.SetRange(Capacity, 3);
                'BR':
                    Row.SetRange("No. of Resources Assigned", 4);
                'BS':
                    Row.SetRange(Name, 'N');
                'ES':
                    Row.SetRange("GFS Stored", 'S');
                'EF':
                    Row.SetRange("GFS Filter", 1);
                'EC':
                    Row.SetRange("GFS Count", 2);
                'EB':
                    Row.SetRange("GFS Bare", 7);
                'ID':
                    Row.SetRange(SystemId, GuidTok);
            end;
        if Marked then
            Row.MarkedOnly(true);
        ObjectZeroCase := (StrPos(Filters, 'GFS Bare') > 0) and (StrPos(Filters, 'System ID') = 0) and not Marked;
        Name := StrSubstNo('%1 seed=%2 marked=%3', SetOrder, Seed, Marked);
        Shown := Filters;
        if Marked then
            Shown := 'Marked: Yes, ' + Filters;
        Observer.Observe(Name + ' filters', Row.GetFilters());
        Observer.Observe(Name + ' names', Row.GetView(true));
        Observer.Observe(Name + ' numbers', Row.GetView(false));
        Observer.Expect(Name + ' filters', Shown);
        Observer.Expect(Name + ' names', 'VERSION(1) SORTING(No.) WHERE(' + Names + ')');
        Observer.Expect(Name + ' numbers', 'VERSION(1) SORTING(Field1) WHERE(' + Numbers + ')');

        Forms := '>;<;=;=>;>=;<=;=<;=><;+;-;First'.Split(';');
        foreach Form in Forms do begin
            if Form = 'First' then
                asserterror Row.FindFirst()
            else
                asserterror Row.Find(Form);
            case true of
                Form = '=':
                    Check(Name + ' ' + Form, 'DB:RecordNotFound', StrSubstNo(NotExistTok, 'Resource Group', 'No.='''''));
                ObjectZeroCase:
                    ObjectZero(Name + ' ' + Form);
                Form in ['>=', '<=']:
                    Check(Name + ' ' + Form, 'DB:RecordNotFound', StrSubstNo(NotExistTok, 'Resource Group', 'No.='''''));
                Form in ['+', '-', 'First']:
                    Check(Name + ' ' + Form, 'DB:NothingInsideFilter', StrSubstNo(WithinTok, 'Resource Group', Filters));
                else
                    Check(Name + ' ' + Form, 'DB:RecordNotFound', StrSubstNo(DirectionTok, 'Resource Group', Form, 'No.='''''));
            end;
        end;
    end;

    // The rest of the text names the calling object and the compiler's version.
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
