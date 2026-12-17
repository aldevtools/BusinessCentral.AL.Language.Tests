// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 6924, runner pull request 10703): GetUrl(Client, Company, Page, 21, Record | RecordRef [, UseFilters]) on the set A
//   settings of GetUrlShapesA.al: a closed RecordRef; the RecordRef forms with a Boolean; Integer, two-field and mixed primary keys; filters on
//   an Integer field, on two fields, with wildcards, ranges and other characters.
// BC versions: 27, 28, 29

table 200100 "LT HS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(3; Qty; Integer) { }
        field(4; Cat; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 200101 "LT HS Int Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 200102 "LT HS Two Code Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Part A"; Code[20]) { }
        field(2; "Part B"; Code[20]) { }
        field(3; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Part A", "Part B") { Clustered = true; }
    }
}

table 200103 "LT HS Code Int Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Part A"; Code[20]) { }
        field(2; "Part N"; Integer) { }
        field(3; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Part A", "Part N") { Clustered = true; }
    }
}

codeunit 200103 "LT HS Closed RecordRef"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; Company: Text; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, Company, ObjectType::Page, 21, RecRef);
            2:
                R := GetUrl(Client, Company, ObjectType::Page, 21, RecRef, false);
            3:
                R := GetUrl(Client, Company, ObjectType::Page, 21, RecRef, true);
        end;
    end;

    var
        Lib: Codeunit "LT HS Lib";

    // State 1: a RecordRef never opened. State 2: opened, then closed. State 3: open, on a record with key A1. State 4: open, no values set.
    local procedure Ref(State: Integer; Form: Integer; Client: ClientType; Company: Text): Text
    var
        RecRef: RecordRef;
        Row: Record "LT HS Row";
        R: Text;
    begin
        case State of
            2:
                begin
                    RecRef.Open(Database::"LT HS Row");
                    RecRef.Close();
                end;
            3:
                begin
                    Row.Init();
                    Row."No." := 'A1';
                    Row.Name := 'Alpha';
                    RecRef.GetTable(Row);
                end;
            4:
                RecRef.Open(Database::"LT HS Row");
        end;
        ClearLastError();
        if TryRef(Form, Client, Company, RecRef, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure Run(State: Integer; Form: Integer; FromIdx: Integer; ToIdx: Integer; Company: Text; var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        for i := FromIdx to ToIdx do
            Observer.Observe(Lib.ClientName(i), Ref(State, Form, Lib.ClientOf(i), Company));
    end;

    [Test]
    procedure NeverOpened_5Args_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 1, 1, 3, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NeverOpened_5Args_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 1, 4, 7, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NeverOpened_5Args_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 1, 8, 11, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NeverOpened_5Args_NoCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 1, 1, 1, '', Observer);
        Run(1, 1, 3, 3, '', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Closed_5Args_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 1, 1, 3, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Closed_5Args_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 1, 4, 7, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Closed_5Args_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 1, 8, 11, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NeverOpened_False_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 2, 1, 3, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NeverOpened_False_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 2, 4, 7, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NeverOpened_True_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 3, 1, 3, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure NeverOpened_True_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 3, 4, 7, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Closed_False_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 2, 1, 3, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Closed_True_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 3, 1, 3, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Open_False_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 2, 1, 3, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Open_False_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 2, 4, 7, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Open_False_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 2, 8, 11, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Open_True_Default_To_Web()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 3, 1, 3, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Open_True_SOAP_To_Api()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 3, 4, 7, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Open_True_Current_To_Desktop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 3, 8, 11, 'My Company', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure OpenNoKeyValues_5Args_Default_Web_Tablet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 1, 1, 1, 'My Company', Observer);
        Run(4, 1, 3, 3, 'My Company', Observer);
        Run(4, 1, 9, 9, 'My Company', Observer);
        Observer.Finish();
    end;
}

codeunit 200104 "LT HS Key Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HS Lib";

    [TryFunction]
    local procedure TryInt(Form: Integer; Client: ClientType; var Rec: Record "LT HS Int Key"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
            3:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, true);
        end;
    end;

    [TryFunction]
    local procedure TryTwo(Form: Integer; Client: ClientType; var Rec: Record "LT HS Two Code Key"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
            3:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, true);
        end;
    end;

    [TryFunction]
    local procedure TryMixed(Form: Integer; Client: ClientType; var Rec: Record "LT HS Code Int Key"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            2:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, false);
            3:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, true);
        end;
    end;

    local procedure IntKeyUrl(Form: Integer; Client: ClientType; var Rec: Record "LT HS Int Key"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryInt(Form, Client, Rec, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure TwoKeyUrl(Form: Integer; Client: ClientType; var Rec: Record "LT HS Two Code Key"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryTwo(Form, Client, Rec, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure MixedKeyUrl(Form: Integer; Client: ClientType; var Rec: Record "LT HS Code Int Key"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryMixed(Form, Client, Rec, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure Clients(Index: Integer): Integer
    begin
        case Index of
            1:
                exit(1);
            2:
                exit(3);
            3:
                exit(4);
            4:
                exit(7);
            5:
                exit(9);
        end;
    end;

    [Test]
    procedure IntegerKey()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Int Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Entry No." := 17;
        Rec.Name := 'Alpha';
        for i := 1 to 5 do begin
            Observer.Observe(Lib.ClientName(Clients(i)) + ' record', IntKeyUrl(1, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' false', IntKeyUrl(2, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true', IntKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        end;
        Observer.Finish();
    end;

    [Test]
    procedure IntegerKey_Filter()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Int Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Entry No." := 17;
        Rec.Name := 'Alpha';
        Rec.SetRange("Entry No.", 17);
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, key filter', IntKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Rec.SetRange("Entry No.");
        Rec.SetRange(Name, 'Alpha');
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, text filter', IntKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Observer.Finish();
    end;

    [Test]
    procedure IntegerKey_Zero_And_Negative()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Int Key";
    begin
        Rec.Init();
        Observer.Observe('Default zero', IntKeyUrl(1, ClientType::Default, Rec));
        Observer.Observe('Web zero', IntKeyUrl(1, ClientType::Web, Rec));
        Rec."Entry No." := -5;
        Observer.Observe('Default negative', IntKeyUrl(1, ClientType::Default, Rec));
        Observer.Observe('Web negative', IntKeyUrl(1, ClientType::Web, Rec));
        Rec."Entry No." := 2147483647;
        Observer.Observe('Default max', IntKeyUrl(1, ClientType::Default, Rec));
        Observer.Observe('Web max', IntKeyUrl(1, ClientType::Web, Rec));
        Observer.Finish();
    end;

    [Test]
    procedure TwoCodeKey()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Two Code Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Part A" := 'A1';
        Rec."Part B" := 'B2';
        Rec.Name := 'Alpha';
        for i := 1 to 5 do begin
            Observer.Observe(Lib.ClientName(Clients(i)) + ' record', TwoKeyUrl(1, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' false', TwoKeyUrl(2, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true', TwoKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        end;
        Observer.Finish();
    end;

    [Test]
    procedure TwoCodeKey_Filter()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Two Code Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Part A" := 'A1';
        Rec."Part B" := 'B2';
        Rec.Name := 'Alpha';
        Rec.SetRange("Part A", 'A1');
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, first key field filter', TwoKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Rec.SetRange("Part B", 'B2');
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, both key field filters', TwoKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Rec.Reset();
        Rec.SetRange(Name, 'Alpha');
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, text filter', TwoKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Observer.Finish();
    end;

    [Test]
    procedure CodeIntegerKey()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Code Int Key";
        i: Integer;
    begin
        Rec.Init();
        Rec."Part A" := 'A1';
        Rec."Part N" := 3;
        Rec.Name := 'Alpha';
        for i := 1 to 5 do begin
            Observer.Observe(Lib.ClientName(Clients(i)) + ' record', MixedKeyUrl(1, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' false', MixedKeyUrl(2, Lib.ClientOf(Clients(i)), Rec));
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true', MixedKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        end;
        Rec.SetRange("Part N", 3);
        for i := 1 to 2 do
            Observer.Observe(Lib.ClientName(Clients(i)) + ' true, integer key field filter', MixedKeyUrl(3, Lib.ClientOf(Clients(i)), Rec));
        Observer.Finish();
    end;
}

codeunit 200105 "LT HS Filter Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT HS Lib";

    [TryFunction]
    local procedure TryRow(Form: Integer; Client: ClientType; var Rec: Record "LT HS Row"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec);
            3:
                R := GetUrl(Client, CompanyName(), ObjectType::Page, 21, Rec, true);
        end;
    end;

    local procedure RowUrl(Form: Integer; Client: ClientType; var Rec: Record "LT HS Row"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRow(Form, Client, Rec, R) then
            exit(Lib.Show(R));
        exit(Lib.Failed());
    end;

    local procedure Fresh(var Rec: Record "LT HS Row")
    begin
        Rec.Reset();
        Rec.Init();
        Rec."No." := 'A1';
        Rec.Name := 'Alpha';
        Rec.Qty := 5;
        Rec.Cat := 'X1';
    end;

    // Default, Windows, Web, Current, Tablet and SOAP with UseFilters true.
    local procedure Show(Label: Text; var Rec: Record "LT HS Row"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe(Label + ' Default', RowUrl(3, ClientType::Default, Rec));
        Observer.Observe(Label + ' Windows', RowUrl(3, ClientType::Windows, Rec));
        Observer.Observe(Label + ' Web', RowUrl(3, ClientType::Web, Rec));
        Observer.Observe(Label + ' Current', RowUrl(3, ClientType::Current, Rec));
        Observer.Observe(Label + ' Tablet', RowUrl(3, ClientType::Tablet, Rec));
        Observer.Observe(Label + ' SOAP', RowUrl(3, ClientType::SOAP, Rec));
    end;

    [Test]
    procedure Text_Field()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'Alpha');
        Show('text equal', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Integer_Field()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Qty, 5);
        Show('integer equal', Rec, Observer);
        Rec.SetRange(Qty, 3, 7);
        Show('integer range', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Integer_Field_Other()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetFilter(Qty, '>%1', 4);
        Show('integer greater', Rec, Observer);
        Rec.SetFilter(Qty, '<>%1', 4);
        Show('integer not equal', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Two_Fields()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'Alpha');
        Rec.SetRange(Qty, 5);
        Show('text and integer', Rec, Observer);
        Rec.Reset();
        Rec.SetRange(Name, 'Alpha');
        Rec.SetRange(Cat, 'X1');
        Show('text and code', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Code_Field_And_Key_Field()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Cat, 'X1');
        Show('code', Rec, Observer);
        Rec.Reset();
        Rec.SetRange("No.", 'A1');
        Show('key field', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Wildcards()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetFilter(Name, 'A*');
        Show('prefix wildcard', Rec, Observer);
        Rec.SetFilter(Name, '*lph*');
        Show('inner wildcard', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Ranges_And_Operators()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetFilter(Name, 'A..C');
        Show('text range', Rec, Observer);
        Rec.SetFilter(Name, '<>Beta');
        Show('text not equal', Rec, Observer);
        Rec.SetFilter(Name, 'Alpha|Beta');
        Show('text or', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Characters_Blank()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'Alpha Beta');
        Show('blank', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Characters_Ampersand()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'A&B');
        Show('ampersand', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Characters_Letters_And_Digit()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Rec.SetRange(Name, 'Alpha1');
        Show('letters and digit', Rec, Observer);
        Observer.Finish();
    end;

    [Test]
    procedure No_Filter_And_Marked_Only()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT HS Row";
    begin
        Fresh(Rec);
        Show('no filter', Rec, Observer);
        Rec.SetRange(Name, 'Alpha');
        Observer.Observe('Default record form, text filter', RowUrl(1, ClientType::Default, Rec));
        Observer.Observe('Web record form, text filter', RowUrl(1, ClientType::Web, Rec));
        Observer.Finish();
    end;
}
