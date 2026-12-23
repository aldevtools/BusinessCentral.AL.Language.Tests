// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects table 52397, pages 52362-52363, codeunit 52378, codeunit 52382
// Probe: AL Runner pull request 10988. A list page over the rows of a filter, opened by the test (RunModal, TestPage OpenView + SetFilter) and by code inside a
// record statement (an OnValidate trigger, an OnInsert trigger of Insert(true)). A key is <column> <filter form><decimals>,
// a value the Ids the page shows, in page order, and the filter text.
// Fact: the page gets the filter as text with the value rounded to 18 decimals. Value set BIG (0.123..., rows 0.01 apart): row 2 reads back
// and formats as 0.123456789012345679, and the equality filter finds it.
// Values: Hit = 0.00000000001234567891 (20 decimals), Long = 0.0000000000123456789199999999 (28 decimals, cut to 20 it is Hit), Lo and Hi
//   one unit of the 20th decimal below and above Hit. Rows: Id 1 = Lo (Amt 1), Id 2 = Hit (Amt 10), Id 3 = Hi (Amt 100).
// BC versions: 27+

page 52362 "DKR P List"
{
    PageType = List;
    SourceTable = "DKR P None";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            field(Filters; FilterText) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        FilterText := Rec.GetFilters();
    end;

    var
        FilterText: Text;
}

page 52363 "DKR S List"
{
    PageType = List;
    SourceTable = "DKR S None";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            field(Filters; FilterText) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        FilterText := Rec.GetFilters();
    end;

    var
        FilterText: Text;
}

table 52397 "DKR Trigger Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Col; Code[10]) { }
        field(3; Form; Code[10]) { }
        field(4; Decimals; Integer) { }
        field(5; Run; Boolean)
        {
            trigger OnValidate()
            var
                Opener: Codeunit "DKR Page Opener";
            begin
                Opener.Open(Col, Form, Decimals, ValueSet);
            end;
        }
        field(6; OnInsertOpens; Boolean) { }
        field(7; ValueSet; Code[10]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Opener: Codeunit "DKR Page Opener";
    begin
        if OnInsertOpens then
            Opener.Open(Col, Form, Decimals, ValueSet);
    end;
}

codeunit 52378 "DKR Page Opener"
{
    procedure Open(Col: Code[10]; Form: Code[10]; Decimals: Integer; ValueSet: Code[10])
    var
        P: Record "DKR P None";
        S: Record "DKR S None";
        Fix: Codeunit "DKR Fixture";
        V: Decimal;
    begin
        V := Fix.ValueOf(ValueSet, Decimals);
        case Col of
            'PK':
                begin
                    case Form of
                        'EQ':
                            P.SetRange(Dc, V);
                        'GE':
                            P.SetFilter(Dc, '>=%1', V);
                        'LT':
                            P.SetFilter(Dc, '<%1', V);
                    end;
                    Page.RunModal(Page::"DKR P List", P);
                end;
            'UQ':
                begin
                    case Form of
                        'EQ':
                            S.SetRange(Uq, V);
                        'GE':
                            S.SetFilter(Uq, '>=%1', V);
                        'LT':
                            S.SetFilter(Uq, '<%1', V);
                    end;
                    Page.RunModal(Page::"DKR S List", S);
                end;
            'PLAIN':
                begin
                    case Form of
                        'EQ':
                            S.SetRange(Nk, V);
                        'GE':
                            S.SetFilter(Nk, '>=%1', V);
                        'LT':
                            S.SetFilter(Nk, '<%1', V);
                    end;
                    Page.RunModal(Page::"DKR S List", S);
                end;
            'NOKEY':
                begin
                    case Form of
                        'EQ':
                            S.SetRange(Loose, V);
                        'GE':
                            S.SetFilter(Loose, '>=%1', V);
                        'LT':
                            S.SetFilter(Loose, '<%1', V);
                    end;
                    Page.RunModal(Page::"DKR S List", S);
                end;
        end;
    end;
}

codeunit 52382 "DKR Nested Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Shown: Text;
        Filters: Text;

    [ModalPageHandler]
    procedure PHandler(var TP: TestPage "DKR P List")
    begin
        Filters := TP.Filters.Value();
        if TP.First() then
            repeat
                Shown += TP.Id.Value();
            until not TP.Next();
    end;

    [ModalPageHandler]
    procedure SHandler(var TP: TestPage "DKR S List")
    begin
        Filters := TP.Filters.Value();
        if TP.First() then
            repeat
                Shown += TP.Id.Value();
            until not TP.Next();
    end;

    [Test]
    [HandlerFunctions('PHandler,SHandler')]
    procedure PageFilter_TestOpened_TinyValuePassedAsTextWithEighteenDecimals()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
        Opener: Codeunit "DKR Page Opener";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'EQ', 28, 'SMALL');
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'EQ', 20, 'SMALL');
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'GE', 28, 'SMALL');
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'GE', 20, 'SMALL');
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'LT', 28, 'SMALL');
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'LT', 20, 'SMALL');
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'EQ', 28, 'SMALL');
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'EQ', 20, 'SMALL');
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'GE', 28, 'SMALL');
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'GE', 20, 'SMALL');
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'LT', 28, 'SMALL');
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'LT', 20, 'SMALL');
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'EQ', 28, 'SMALL');
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'EQ', 20, 'SMALL');
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'GE', 28, 'SMALL');
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'GE', 20, 'SMALL');
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'LT', 28, 'SMALL');
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'LT', 20, 'SMALL');
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'EQ', 28, 'SMALL');
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'EQ', 20, 'SMALL');
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'GE', 28, 'SMALL');
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'GE', 20, 'SMALL');
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'LT', 28, 'SMALL');
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'LT', 20, 'SMALL');
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        Observer.Expect('Pk eq28', ' []');
        Observer.Expect('Pk eq20', ' []');
        Observer.Expect('Pk ge28', ' []');
        Observer.Expect('Pk ge20', ' []');
        Observer.Expect('Pk lt28', '123 [Dc: <0.000000000012345679]');
        Observer.Expect('Pk lt20', '123 [Dc: <0.000000000012345679]');
        Observer.Expect('Uq eq28', ' []');
        Observer.Expect('Uq eq20', ' []');
        Observer.Expect('Uq ge28', ' []');
        Observer.Expect('Uq ge20', ' []');
        Observer.Expect('Uq lt28', '123 [Uq: <0.000000000012345679]');
        Observer.Expect('Uq lt20', '123 [Uq: <0.000000000012345679]');
        Observer.Expect('Plain eq28', ' []');
        Observer.Expect('Plain eq20', ' []');
        Observer.Expect('Plain ge28', ' []');
        Observer.Expect('Plain ge20', ' []');
        Observer.Expect('Plain lt28', '123 [Nk: <0.000000000012345679]');
        Observer.Expect('Plain lt20', '123 [Nk: <0.000000000012345679]');
        Observer.Expect('NoKey eq28', ' []');
        Observer.Expect('NoKey eq20', ' []');
        Observer.Expect('NoKey ge28', ' []');
        Observer.Expect('NoKey ge20', ' []');
        Observer.Expect('NoKey lt28', '123 [Loose: <0.000000000012345679]');
        Observer.Expect('NoKey lt20', '123 [Loose: <0.000000000012345679]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHandler,SHandler')]
    procedure PageFilter_TestOpened_ValueNearTwoRoundedToEighteenDecimalsIsTwo()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
        Opener: Codeunit "DKR Page Opener";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'EQ', 28, 'INT');
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'EQ', 20, 'INT');
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'GE', 28, 'INT');
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'GE', 20, 'INT');
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'LT', 28, 'INT');
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'LT', 20, 'INT');
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'EQ', 28, 'INT');
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'EQ', 20, 'INT');
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'GE', 28, 'INT');
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'GE', 20, 'INT');
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'LT', 28, 'INT');
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'LT', 20, 'INT');
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'EQ', 28, 'INT');
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'EQ', 20, 'INT');
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'GE', 28, 'INT');
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'GE', 20, 'INT');
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'LT', 28, 'INT');
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'LT', 20, 'INT');
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'EQ', 28, 'INT');
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'EQ', 20, 'INT');
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'GE', 28, 'INT');
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'GE', 20, 'INT');
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'LT', 28, 'INT');
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'LT', 20, 'INT');
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        Observer.Expect('Pk eq28', '2 [Dc: 2]');
        Observer.Expect('Pk eq20', '2 [Dc: 2]');
        Observer.Expect('Pk ge28', '23 [Dc: >=2]');
        Observer.Expect('Pk ge20', '23 [Dc: >=2]');
        Observer.Expect('Pk lt28', '1 [Dc: <2]');
        Observer.Expect('Pk lt20', '1 [Dc: <2]');
        Observer.Expect('Uq eq28', '2 [Uq: 2]');
        Observer.Expect('Uq eq20', '2 [Uq: 2]');
        Observer.Expect('Uq ge28', '23 [Uq: >=2]');
        Observer.Expect('Uq ge20', '23 [Uq: >=2]');
        Observer.Expect('Uq lt28', '1 [Uq: <2]');
        Observer.Expect('Uq lt20', '1 [Uq: <2]');
        Observer.Expect('Plain eq28', '2 [Nk: 2]');
        Observer.Expect('Plain eq20', '2 [Nk: 2]');
        Observer.Expect('Plain ge28', '23 [Nk: >=2]');
        Observer.Expect('Plain ge20', '23 [Nk: >=2]');
        Observer.Expect('Plain lt28', '1 [Nk: <2]');
        Observer.Expect('Plain lt20', '1 [Nk: <2]');
        Observer.Expect('NoKey eq28', '2 [Loose: 2]');
        Observer.Expect('NoKey eq20', '2 [Loose: 2]');
        Observer.Expect('NoKey ge28', '23 [Loose: >=2]');
        Observer.Expect('NoKey ge20', '23 [Loose: >=2]');
        Observer.Expect('NoKey lt28', '1 [Loose: <2]');
        Observer.Expect('NoKey lt20', '1 [Loose: <2]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHandler,SHandler')]
    procedure PageFilter_OnValidate_TinyValuePassedAsTextWithEighteenDecimals()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'PK';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'PK';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'PK';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'PK';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'PK';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'PK';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'UQ';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'UQ';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'UQ';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'UQ';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'UQ';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'UQ';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'PLAIN';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'PLAIN';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'PLAIN';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'PLAIN';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'PLAIN';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'PLAIN';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'NOKEY';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'NOKEY';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'NOKEY';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'NOKEY';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'NOKEY';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'NOKEY';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.Validate(Run, true);
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        Observer.Expect('Pk eq28', ' []');
        Observer.Expect('Pk eq20', ' []');
        Observer.Expect('Pk ge28', ' []');
        Observer.Expect('Pk ge20', ' []');
        Observer.Expect('Pk lt28', '123 [Dc: <0.000000000012345679]');
        Observer.Expect('Pk lt20', '123 [Dc: <0.000000000012345679]');
        Observer.Expect('Uq eq28', ' []');
        Observer.Expect('Uq eq20', ' []');
        Observer.Expect('Uq ge28', ' []');
        Observer.Expect('Uq ge20', ' []');
        Observer.Expect('Uq lt28', '123 [Uq: <0.000000000012345679]');
        Observer.Expect('Uq lt20', '123 [Uq: <0.000000000012345679]');
        Observer.Expect('Plain eq28', ' []');
        Observer.Expect('Plain eq20', ' []');
        Observer.Expect('Plain ge28', ' []');
        Observer.Expect('Plain ge20', ' []');
        Observer.Expect('Plain lt28', '123 [Nk: <0.000000000012345679]');
        Observer.Expect('Plain lt20', '123 [Nk: <0.000000000012345679]');
        Observer.Expect('NoKey eq28', ' []');
        Observer.Expect('NoKey eq20', ' []');
        Observer.Expect('NoKey ge28', ' []');
        Observer.Expect('NoKey ge20', ' []');
        Observer.Expect('NoKey lt28', '123 [Loose: <0.000000000012345679]');
        Observer.Expect('NoKey lt20', '123 [Loose: <0.000000000012345679]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHandler,SHandler')]
    procedure PageFilter_OnValidate_ValueNearTwoRoundedToEighteenDecimalsIsTwo()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'PK';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'PK';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'PK';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'PK';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'PK';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'PK';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'UQ';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'UQ';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'UQ';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'UQ';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'UQ';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'UQ';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'PLAIN';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'PLAIN';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'PLAIN';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'PLAIN';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'PLAIN';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'PLAIN';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'NOKEY';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'NOKEY';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'NOKEY';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'NOKEY';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'NOKEY';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'NOKEY';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.Validate(Run, true);
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        Observer.Expect('Pk eq28', '2 [Dc: 2]');
        Observer.Expect('Pk eq20', '2 [Dc: 2]');
        Observer.Expect('Pk ge28', '23 [Dc: >=2]');
        Observer.Expect('Pk ge20', '23 [Dc: >=2]');
        Observer.Expect('Pk lt28', '1 [Dc: <2]');
        Observer.Expect('Pk lt20', '1 [Dc: <2]');
        Observer.Expect('Uq eq28', '2 [Uq: 2]');
        Observer.Expect('Uq eq20', '2 [Uq: 2]');
        Observer.Expect('Uq ge28', '23 [Uq: >=2]');
        Observer.Expect('Uq ge20', '23 [Uq: >=2]');
        Observer.Expect('Uq lt28', '1 [Uq: <2]');
        Observer.Expect('Uq lt20', '1 [Uq: <2]');
        Observer.Expect('Plain eq28', '2 [Nk: 2]');
        Observer.Expect('Plain eq20', '2 [Nk: 2]');
        Observer.Expect('Plain ge28', '23 [Nk: >=2]');
        Observer.Expect('Plain ge20', '23 [Nk: >=2]');
        Observer.Expect('Plain lt28', '1 [Nk: <2]');
        Observer.Expect('Plain lt20', '1 [Nk: <2]');
        Observer.Expect('NoKey eq28', '2 [Loose: 2]');
        Observer.Expect('NoKey eq20', '2 [Loose: 2]');
        Observer.Expect('NoKey ge28', '23 [Loose: >=2]');
        Observer.Expect('NoKey ge20', '23 [Loose: >=2]');
        Observer.Expect('NoKey lt28', '1 [Loose: <2]');
        Observer.Expect('NoKey lt20', '1 [Loose: <2]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHandler,SHandler')]
    procedure PageFilter_OnInsert_TinyValuePassedAsTextWithEighteenDecimals()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'PK';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'PK';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'PK';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'PK';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'PK';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'PK';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'UQ';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'UQ';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'UQ';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'UQ';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'UQ';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'UQ';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'PLAIN';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'PLAIN';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'PLAIN';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'PLAIN';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'PLAIN';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'PLAIN';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'NOKEY';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'NOKEY';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'NOKEY';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'NOKEY';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'NOKEY';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'NOKEY';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'SMALL';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        Observer.Expect('Pk eq28', ' []');
        Observer.Expect('Pk eq20', ' []');
        Observer.Expect('Pk ge28', ' []');
        Observer.Expect('Pk ge20', ' []');
        Observer.Expect('Pk lt28', '123 [Dc: <0.000000000012345679]');
        Observer.Expect('Pk lt20', '123 [Dc: <0.000000000012345679]');
        Observer.Expect('Uq eq28', ' []');
        Observer.Expect('Uq eq20', ' []');
        Observer.Expect('Uq ge28', ' []');
        Observer.Expect('Uq ge20', ' []');
        Observer.Expect('Uq lt28', '123 [Uq: <0.000000000012345679]');
        Observer.Expect('Uq lt20', '123 [Uq: <0.000000000012345679]');
        Observer.Expect('Plain eq28', ' []');
        Observer.Expect('Plain eq20', ' []');
        Observer.Expect('Plain ge28', ' []');
        Observer.Expect('Plain ge20', ' []');
        Observer.Expect('Plain lt28', '123 [Nk: <0.000000000012345679]');
        Observer.Expect('Plain lt20', '123 [Nk: <0.000000000012345679]');
        Observer.Expect('NoKey eq28', ' []');
        Observer.Expect('NoKey eq20', ' []');
        Observer.Expect('NoKey ge28', ' []');
        Observer.Expect('NoKey ge20', ' []');
        Observer.Expect('NoKey lt28', '123 [Loose: <0.000000000012345679]');
        Observer.Expect('NoKey lt20', '123 [Loose: <0.000000000012345679]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHandler,SHandler')]
    procedure PageFilter_OnInsert_ValueNearTwoRoundedToEighteenDecimalsIsTwo()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'PK';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'PK';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'PK';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'PK';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'PK';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'PK';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'UQ';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'UQ';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'UQ';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'UQ';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'UQ';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'UQ';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'PLAIN';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'PLAIN';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'PLAIN';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'PLAIN';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'PLAIN';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'PLAIN';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 1;
        H.Col := 'NOKEY';
        H.Form := 'EQ';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 2;
        H.Col := 'NOKEY';
        H.Form := 'EQ';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 3;
        H.Col := 'NOKEY';
        H.Form := 'GE';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 4;
        H.Col := 'NOKEY';
        H.Form := 'GE';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 5;
        H.Col := 'NOKEY';
        H.Form := 'LT';
        H.Decimals := 28;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        H.Init();
        H.Id := 6;
        H.Col := 'NOKEY';
        H.Form := 'LT';
        H.Decimals := 20;
        H.ValueSet := 'INT';
        H.OnInsertOpens := true;
        H.Insert(true);
        Commit();
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        Observer.Expect('Pk eq28', '2 [Dc: 2]');
        Observer.Expect('Pk eq20', '2 [Dc: 2]');
        Observer.Expect('Pk ge28', '23 [Dc: >=2]');
        Observer.Expect('Pk ge20', '23 [Dc: >=2]');
        Observer.Expect('Pk lt28', '1 [Dc: <2]');
        Observer.Expect('Pk lt20', '1 [Dc: <2]');
        Observer.Expect('Uq eq28', '2 [Uq: 2]');
        Observer.Expect('Uq eq20', '2 [Uq: 2]');
        Observer.Expect('Uq ge28', '23 [Uq: >=2]');
        Observer.Expect('Uq ge20', '23 [Uq: >=2]');
        Observer.Expect('Uq lt28', '1 [Uq: <2]');
        Observer.Expect('Uq lt20', '1 [Uq: <2]');
        Observer.Expect('Plain eq28', '2 [Nk: 2]');
        Observer.Expect('Plain eq20', '2 [Nk: 2]');
        Observer.Expect('Plain ge28', '23 [Nk: >=2]');
        Observer.Expect('Plain ge20', '23 [Nk: >=2]');
        Observer.Expect('Plain lt28', '1 [Nk: <2]');
        Observer.Expect('Plain lt20', '1 [Nk: <2]');
        Observer.Expect('NoKey eq28', '2 [Loose: 2]');
        Observer.Expect('NoKey eq20', '2 [Loose: 2]');
        Observer.Expect('NoKey ge28', '23 [Loose: >=2]');
        Observer.Expect('NoKey ge20', '23 [Loose: >=2]');
        Observer.Expect('NoKey lt28', '1 [Loose: <2]');
        Observer.Expect('NoKey lt20', '1 [Loose: <2]');
        Observer.Verify();
    end;

    [Test]
    procedure PageFilter_TestPageSetFilter_TinyValuePassedAsTextWithEighteenDecimals()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
        TPP: TestPage "DKR P List";
        TPS: TestPage "DKR S List";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '>=' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '>=' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '<' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '<' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '>=' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '>=' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '<' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '<' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '>=' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '>=' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '<' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '<' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'SMALL');
        Commit();
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '>=' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '>=' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '<' + Format(Fix.ValueOf('SMALL', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '<' + Format(Fix.ValueOf('SMALL', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        Observer.Expect('Pk eq28', ' [0.000000000012345679]');
        Observer.Expect('Pk eq20', ' [0.000000000012345679]');
        Observer.Expect('Pk ge28', ' [>=0.000000000012345679]');
        Observer.Expect('Pk ge20', ' [>=0.000000000012345679]');
        Observer.Expect('Pk lt28', '123 [<0.000000000012345679]');
        Observer.Expect('Pk lt20', '123 [<0.000000000012345679]');
        Observer.Expect('Uq eq28', ' [0.000000000012345679]');
        Observer.Expect('Uq eq20', ' [0.000000000012345679]');
        Observer.Expect('Uq ge28', ' [>=0.000000000012345679]');
        Observer.Expect('Uq ge20', ' [>=0.000000000012345679]');
        Observer.Expect('Uq lt28', '123 [<0.000000000012345679]');
        Observer.Expect('Uq lt20', '123 [<0.000000000012345679]');
        Observer.Expect('Plain eq28', ' [0.000000000012345679]');
        Observer.Expect('Plain eq20', ' [0.000000000012345679]');
        Observer.Expect('Plain ge28', ' [>=0.000000000012345679]');
        Observer.Expect('Plain ge20', ' [>=0.000000000012345679]');
        Observer.Expect('Plain lt28', '123 [<0.000000000012345679]');
        Observer.Expect('Plain lt20', '123 [<0.000000000012345679]');
        Observer.Expect('NoKey eq28', ' [0.000000000012345679]');
        Observer.Expect('NoKey eq20', ' [0.000000000012345679]');
        Observer.Expect('NoKey ge28', ' [>=0.000000000012345679]');
        Observer.Expect('NoKey ge20', ' [>=0.000000000012345679]');
        Observer.Expect('NoKey lt28', '123 [<0.000000000012345679]');
        Observer.Expect('NoKey lt20', '123 [<0.000000000012345679]');
        Observer.Verify();
    end;

    [Test]
    procedure PageFilter_TestPageSetFilter_ValueNearTwoRoundedToEighteenDecimalsIsTwo()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
        TPP: TestPage "DKR P List";
        TPS: TestPage "DKR S List";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '>=' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '>=' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '<' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPP.OpenView();
        TPP.Filter.SetFilter(Dc, '<' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPP.Filter.GetFilter(Dc);
        if TPP.First() then
            repeat
                Shown += TPP.Id.Value();
            until not TPP.Next();
        TPP.Close();
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '>=' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '>=' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '<' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Uq, '<' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Uq);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '>=' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '>=' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '<' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Nk, '<' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Nk);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'INT');
        Commit();
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '>=' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '>=' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '<' + Format(Fix.ValueOf('INT', 28), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        TPS.OpenView();
        TPS.Filter.SetFilter(Loose, '<' + Format(Fix.ValueOf('INT', 20), 0, 9));
        Filters := TPS.Filter.GetFilter(Loose);
        if TPS.First() then
            repeat
                Shown += TPS.Id.Value();
            until not TPS.Next();
        TPS.Close();
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        Observer.Expect('Pk eq28', '2 [2]');
        Observer.Expect('Pk eq20', '2 [2]');
        Observer.Expect('Pk ge28', '23 [>=2]');
        Observer.Expect('Pk ge20', '23 [>=2]');
        Observer.Expect('Pk lt28', '1 [<2]');
        Observer.Expect('Pk lt20', '1 [<2]');
        Observer.Expect('Uq eq28', '2 [2]');
        Observer.Expect('Uq eq20', '2 [2]');
        Observer.Expect('Uq ge28', '23 [>=2]');
        Observer.Expect('Uq ge20', '23 [>=2]');
        Observer.Expect('Uq lt28', '1 [<2]');
        Observer.Expect('Uq lt20', '1 [<2]');
        Observer.Expect('Plain eq28', '2 [2]');
        Observer.Expect('Plain eq20', '2 [2]');
        Observer.Expect('Plain ge28', '23 [>=2]');
        Observer.Expect('Plain ge20', '23 [>=2]');
        Observer.Expect('Plain lt28', '1 [<2]');
        Observer.Expect('Plain lt20', '1 [<2]');
        Observer.Expect('NoKey eq28', '2 [2]');
        Observer.Expect('NoKey eq20', '2 [2]');
        Observer.Expect('NoKey ge28', '23 [>=2]');
        Observer.Expect('NoKey ge20', '23 [>=2]');
        Observer.Expect('NoKey lt28', '1 [<2]');
        Observer.Expect('NoKey lt20', '1 [<2]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHandler,SHandler')]
    procedure PageFilter_TestOpened_ValueAboveOneTenthShowsRowTwoAtEighteenDecimals()
    var
        Fix: Codeunit "DKR Fixture";
        H: Record "DKR Trigger Host";
        Opener: Codeunit "DKR Page Opener";
        P: Record "DKR P None";
        S: Record "DKR S None";
    begin
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR P None", 'BIG');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'EQ', 28, 'BIG');
        Observer.Observe('Pk eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'EQ', 20, 'BIG');
        Observer.Observe('Pk eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'GE', 28, 'BIG');
        Observer.Observe('Pk ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'GE', 20, 'BIG');
        Observer.Observe('Pk ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'LT', 28, 'BIG');
        Observer.Observe('Pk lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PK', 'LT', 20, 'BIG');
        Observer.Observe('Pk lt20', Shown + ' [' + Filters + ']');
        P.Reset();
        P.SetRange(Id, 2);
        P.FindFirst();
        Observer.Observe('Pk stored row 2', Format(P.Dc, 0, 9));
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'BIG');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'EQ', 28, 'BIG');
        Observer.Observe('Uq eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'EQ', 20, 'BIG');
        Observer.Observe('Uq eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'GE', 28, 'BIG');
        Observer.Observe('Uq ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'GE', 20, 'BIG');
        Observer.Observe('Uq ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'LT', 28, 'BIG');
        Observer.Observe('Uq lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('UQ', 'LT', 20, 'BIG');
        Observer.Observe('Uq lt20', Shown + ' [' + Filters + ']');
        S.Reset();
        S.SetRange(Id, 2);
        S.FindFirst();
        Observer.Observe('Uq stored row 2', Format(S.Uq, 0, 9));
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'BIG');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'EQ', 28, 'BIG');
        Observer.Observe('Plain eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'EQ', 20, 'BIG');
        Observer.Observe('Plain eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'GE', 28, 'BIG');
        Observer.Observe('Plain ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'GE', 20, 'BIG');
        Observer.Observe('Plain ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'LT', 28, 'BIG');
        Observer.Observe('Plain lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('PLAIN', 'LT', 20, 'BIG');
        Observer.Observe('Plain lt20', Shown + ' [' + Filters + ']');
        S.Reset();
        S.SetRange(Id, 2);
        S.FindFirst();
        Observer.Observe('Plain stored row 2', Format(S.Nk, 0, 9));
        H.DeleteAll();
        Fix.SeedSet(Database::"DKR S None", 'BIG');
        Commit();
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'EQ', 28, 'BIG');
        Observer.Observe('NoKey eq28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'EQ', 20, 'BIG');
        Observer.Observe('NoKey eq20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'GE', 28, 'BIG');
        Observer.Observe('NoKey ge28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'GE', 20, 'BIG');
        Observer.Observe('NoKey ge20', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'LT', 28, 'BIG');
        Observer.Observe('NoKey lt28', Shown + ' [' + Filters + ']');
        Shown := '';
        Filters := '';
        Opener.Open('NOKEY', 'LT', 20, 'BIG');
        Observer.Observe('NoKey lt20', Shown + ' [' + Filters + ']');
        S.Reset();
        S.SetRange(Id, 2);
        S.FindFirst();
        Observer.Observe('NoKey stored row 2', Format(S.Loose, 0, 9));
        Observer.Expect('Pk eq28', '2 [Dc: 0.123456789012345679]');
        Observer.Expect('Pk eq20', '2 [Dc: 0.123456789012345679]');
        Observer.Expect('Pk ge28', '23 [Dc: >=0.123456789012345679]');
        Observer.Expect('Pk ge20', '23 [Dc: >=0.123456789012345679]');
        Observer.Expect('Pk lt28', '1 [Dc: <0.123456789012345679]');
        Observer.Expect('Pk lt20', '1 [Dc: <0.123456789012345679]');
        Observer.Expect('Pk stored row 2', '0.123456789012345679');
        Observer.Expect('Uq eq28', '2 [Uq: 0.123456789012345679]');
        Observer.Expect('Uq eq20', '2 [Uq: 0.123456789012345679]');
        Observer.Expect('Uq ge28', '23 [Uq: >=0.123456789012345679]');
        Observer.Expect('Uq ge20', '23 [Uq: >=0.123456789012345679]');
        Observer.Expect('Uq lt28', '1 [Uq: <0.123456789012345679]');
        Observer.Expect('Uq lt20', '1 [Uq: <0.123456789012345679]');
        Observer.Expect('Uq stored row 2', '0.123456789012345679');
        Observer.Expect('Plain eq28', '2 [Nk: 0.123456789012345679]');
        Observer.Expect('Plain eq20', '2 [Nk: 0.123456789012345679]');
        Observer.Expect('Plain ge28', '23 [Nk: >=0.123456789012345679]');
        Observer.Expect('Plain ge20', '23 [Nk: >=0.123456789012345679]');
        Observer.Expect('Plain lt28', '1 [Nk: <0.123456789012345679]');
        Observer.Expect('Plain lt20', '1 [Nk: <0.123456789012345679]');
        Observer.Expect('Plain stored row 2', '0.123456789012345679');
        Observer.Expect('NoKey eq28', '2 [Loose: 0.123456789012345679]');
        Observer.Expect('NoKey eq20', '2 [Loose: 0.123456789012345679]');
        Observer.Expect('NoKey ge28', '23 [Loose: >=0.123456789012345679]');
        Observer.Expect('NoKey ge20', '23 [Loose: >=0.123456789012345679]');
        Observer.Expect('NoKey lt28', '1 [Loose: <0.123456789012345679]');
        Observer.Expect('NoKey lt20', '1 [Loose: <0.123456789012345679]');
        Observer.Expect('NoKey stored row 2', '0.123456789012345679');
        Observer.Verify();
    end;
}
