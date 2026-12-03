// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 97411-97417
// Probe: written against BC 27.5, 28.5 and 29.0 (observed locally, confirmed by the corpus CI matrix); every literal asserted below is what BC produced.
// Facts: Evaluate(RecordId, Text) when the text names the table by its NUMBER ("<number>: <key>"): blanks around the number and colon, leading zero, plus sign, decimal, empty key,
//   number alone, one-field and composite keys (too few and too many key values), unknown and out-of-range numbers, platform and base tables, quoted numbers and names,
//   a table whose NAME is digits (the name wins over the number of another table). Prior value after a failed and a successful Evaluate; Format(RecordId, 0, 9) round trip.
//   The name form is pinned in P128EvalRecordId.al and EvaluateRecordIdComposite.al.
// BC versions: 27, 28, 29

table 97411 "SSX Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 97412 "SSX Composite"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Line; Integer) { }
    }
    keys { key(PK; Code, Line) { Clustered = true; } }
}

table 97413 "SSX IntKey"
{
    DataClassification = SystemMetadata;
    fields { field(1; No; Integer) { } }
    keys { key(PK; No) { Clustered = true; } }
}

table 97414 "SSX Pair A"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 97415 "SSX With Space.Dot"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 97416 "97414"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 97417 "97499"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

codeunit 97456 "SSX Evaluate RecordId"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Ev(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
    begin
        Clear(R);
        Ok := Evaluate(R, Txt);
        O.Observe(Name, Format(Ok) + '|' + Format(R) + '|' + Format(R.TableNo()) + '|' + Format(R, 0, 9));
    end;

    [TryFunction]
    local procedure TryStmt(Txt: Text; var R: RecordId)
    begin
        Evaluate(R, Txt);
    end;

    local procedure Stmt(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
    begin
        Clear(R);
        ClearLastError();
        if TryStmt(Txt, R) then
            O.Observe(Name, 'ok|' + Format(R) + '|' + Format(R.TableNo()))
        else
            O.Observe(Name, 'err:' + GetLastErrorCode() + '|' + GetLastErrorText() + '|' + Format(R.TableNo()));
    end;

    [Test]
    procedure RecordId_TableNumber_OneFieldKey()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name control', 'SSX Row: E1');
        Ev(O, 'number', '97411: E1');
        Ev(O, 'number no blank', '97411:E1');
        Ev(O, 'number blank before colon', '97411 : E1');
        Ev(O, 'number leading blank', ' 97411: E1');
        Ev(O, 'number two blanks after colon', '97411:  E1');
        Ev(O, 'number leading zero', '097411: E1');
        Ev(O, 'number plus sign', '+97411: E1');
        Ev(O, 'number decimal', '97411.0: E1');
        Ev(O, 'number empty key', '97411: ');
        Ev(O, 'number only', '97411');
        Ev(O, 'number colon only', '97411:');
        Ev(O, 'int key table number', '97413: 7');
        Ev(O, 'int key table number bad key', '97413: abc');
        Ev(O, 'int key table name', 'SSX IntKey: 7');
        Ev(O, 'code key lower digits', '97411: e1');
        Ev(O, 'code key too long', '97411: 123456789012345678901');
        Stmt(O, 'stmt number', '97411: E1');
        Stmt(O, 'stmt unknown number', '99999: E1');
        O.Expect('name control', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('number', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('number no blank', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('number blank before colon', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('number leading blank', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('number two blanks after colon', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('number leading zero', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('number plus sign', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('number decimal', 'No||0|');
        O.Expect('number empty key', 'Yes|SSX Row|97411|SSX Row');
        O.Expect('number only', 'Yes|SSX Row|97411|SSX Row');
        O.Expect('number colon only', 'Yes|SSX Row|97411|SSX Row');
        O.Expect('int key table number', 'Yes|SSX IntKey: 7|97413|SSX IntKey: 7');
        O.Expect('int key table number bad key', 'No||0|');
        O.Expect('int key table name', 'Yes|SSX IntKey: 7|97413|SSX IntKey: 7');
        O.Expect('code key lower digits', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('code key too long', 'No||0|');
        O.Expect('stmt number', 'ok|SSX Row: E1|97411');
        O.Expect('stmt unknown number', 'ok|Table 99999|99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TableNumber_Unknown()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'unknown number', '99999: E1');
        Ev(O, 'zero', '0: E1');
        Ev(O, 'negative', '-1: E1');
        Ev(O, 'huge', '99999999999: E1');
        Ev(O, 'platform table number', '2000000006: x');
        Ev(O, 'base table number 3 (Payment Terms)', '3: NET30');
        Ev(O, 'unknown name', 'No Such Table: E1');
        Ev(O, 'number then name', '97411 SSX Row: E1');
        Ev(O, 'name colon number', 'SSX Row: 97411');
        Stmt(O, 'stmt unknown name', 'No Such Table: E1');
        O.Expect('unknown number', 'Yes|Table 99999|99999|Table 99999');
        O.Expect('zero', 'No||0|');
        O.Expect('negative', 'No||0|');
        O.Expect('huge', 'No||0|');
        O.Expect('platform table number', 'Yes|Company: x|2000000006|[System.Environment.Company]: x');
        O.Expect('base table number 3 (Payment Terms)', 'Yes|Payment Terms: NET30|3|[Microsoft.Foundation.PaymentTerms.Payment Terms]: NET30');
        O.Expect('unknown name', 'No||0|');
        O.Expect('number then name', 'No||0|');
        O.Expect('name colon number', 'Yes|SSX Row: 97411|97411|SSX Row: 97411');
        O.Expect('stmt unknown name', 'err:Evaluate|The value "No Such Table: E1" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TableNumber_Composite()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name composite', 'SSX Composite: A,5');
        Ev(O, 'number composite', '97412: A,5');
        Ev(O, 'number composite blank after comma', '97412: A, 5');
        Ev(O, 'number composite too few', '97412: A');
        Ev(O, 'number composite too many', '97412: A,5,6');
        Ev(O, 'number composite bad second', '97412: A,x');
        Ev(O, 'number composite quoted', '97412: "A,B",5');
        O.Expect('name composite', 'Yes|SSX Composite: A,5|97412|SSX Composite: A,5');
        O.Expect('number composite', 'Yes|SSX Composite: A,5|97412|SSX Composite: A,5');
        O.Expect('number composite blank after comma', 'Yes|SSX Composite: A,5|97412|SSX Composite: A,5');
        O.Expect('number composite too few', 'Yes|SSX Composite: A|97412|SSX Composite: A');
        O.Expect('number composite too many', 'No||0|');
        O.Expect('number composite bad second', 'No||0|');
        O.Expect('number composite quoted', 'Yes|SSX Composite: "A,B",5|97412|SSX Composite: "A,B",5');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TableNumber_Quoting()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'quoted name', '"SSX Row": E1');
        Ev(O, 'single quoted name', '''SSX Row'': E1');
        Ev(O, 'quoted number', '"97411": E1');
        Ev(O, 'single quoted number', '''97411'': E1');
        Ev(O, 'number equal to the name of another table', '97414: E1');
        Ev(O, 'name of that other table quoted', '"97414": E1');
        Ev(O, 'number of no table, name of a table', '97499: E1');
        Ev(O, 'number of no table, name quoted', '"97499": E1');
        Ev(O, 'pair a by name', 'SSX Pair A: E1');
        Ev(O, 'name dotted', 'SSX With Space.Dot: E1');
        Ev(O, 'name dotted quoted', '"SSX With Space.Dot": E1');
        Ev(O, 'number of dotted table', '97415: E1');
        Ev(O, 'lower case name', 'ssx row: E1');
        Ev(O, 'upper case name', 'SSX ROW: E1');
        O.Expect('quoted name', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('single quoted name', 'No||0|');
        O.Expect('quoted number', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('single quoted number', 'No||0|');
        O.Expect('number equal to the name of another table', 'Yes|97414: E1|97416|97414: E1');
        O.Expect('name of that other table quoted', 'Yes|97414: E1|97416|97414: E1');
        O.Expect('number of no table, name of a table', 'Yes|97499: E1|97417|97499: E1');
        O.Expect('number of no table, name quoted', 'Yes|97499: E1|97417|97499: E1');
        O.Expect('pair a by name', 'Yes|SSX Pair A: E1|97414|SSX Pair A: E1');
        O.Expect('name dotted', 'Yes|SSX With Space.Dot: E1|97415|SSX With Space.Dot: E1');
        O.Expect('name dotted quoted', 'Yes|SSX With Space.Dot: E1|97415|SSX With Space.Dot: E1');
        O.Expect('number of dotted table', 'Yes|SSX With Space.Dot: E1|97415|SSX With Space.Dot: E1');
        O.Expect('lower case name', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Expect('upper case name', 'Yes|SSX Row: E1|97411|SSX Row: E1');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TableNumber_Format9AndRoundTrip()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
        R2: RecordId;
        Rec: Record "SSX Row";
        Ok: Boolean;
    begin
        Rec.DeleteAll();
        Rec.Code := 'E1';
        Rec.Insert();
        Ok := Evaluate(R, '97411: E1');
        O.Observe('number equals record id', Format(Ok) + '|' + Format(R = Rec.RecordId));
        Ok := Evaluate(R2, Format(R, 0, 9));
        O.Observe('format 9 round trip', Format(Ok) + '|' + Format(R2 = R));
        Ok := Evaluate(R2, '97411: E1', 9);
        O.Observe('number format 9 arg', Format(Ok) + '|' + Format(R2) + '|' + Format(R2.TableNo()));
        Ok := Evaluate(R2, '97411: E1', 0);
        O.Observe('number format 0 arg', Format(Ok) + '|' + Format(R2) + '|' + Format(R2.TableNo()));
        R2 := Rec.RecordId;
        Ok := Evaluate(R2, '99999: E1');
        O.Observe('prior value kept on failure', Format(Ok) + '|' + Format(R2));
        Ok := Evaluate(R2, '97413: 7');
        O.Observe('prior value replaced', Format(Ok) + '|' + Format(R2));
        O.Observe('format 9 of number result', Format(R2, 0, 9));
        O.Expect('number equals record id', 'Yes|Yes');
        O.Expect('format 9 round trip', 'Yes|Yes');
        O.Expect('number format 9 arg', 'Yes|SSX Row: E1|97411');
        O.Expect('number format 0 arg', 'Yes|SSX Row: E1|97411');
        O.Expect('prior value kept on failure', 'Yes|Table 99999');
        O.Expect('prior value replaced', 'Yes|SSX IntKey: 7');
        O.Expect('format 9 of number result', 'SSX IntKey: 7');
        O.Verify();
    end;
}
