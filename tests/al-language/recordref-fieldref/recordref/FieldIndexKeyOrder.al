// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-fieldindex-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 81840 "LT FKS Second Row" of FvcIntegerIntoPkDateSteps.al; own tables 59266 to 59271, tableextension 59266;
//   test codeunit 59266
// local object: the place of the primary key among the fields is what the cells need.
// Probe (AL Runner issue 9264): which field is RecordRef.FieldIndex(n) in a table of an app whose primary key is not its first field? Platform tables list
//   the key fields first (session-system/W6SessionTimeZone.al), and the FlowFilters and FlowFields last (metadata/platform-tables/CustomReportLayoutColumns.al).
//   FieldIndexTwo of corpus pull request 2321 wrote an Integer through FieldIndex(2) of "LT FKS Second Row" and the write did not fail.
// Cells Order_<cell>, <key> in brackets. Each reads FieldCount (<key>_count) and the Number of FieldIndex(1) to FieldIndex(FieldCount), joined by commas (<key>_order):
//     KeyLast (keylast): the key field is the last one; a field of a table extension
//     KeyLastTemporary (keylasttemp): the same table opened as temporary
//     KeyLastGetTable (keylastgettable): the same table by RR.GetTable of a Record
//     TwoKeys (twokeys): the key has field 4 and then field 2
//     DeclaredOrder (declared): the fields are declared as 5, 1, 3, 2 and the key is field 3
//     FlowFields (flow): field 2 is a FlowFilter, field 3 a FlowField, and the key is field 4
//     ClusteredSecond (clustered): the primary key is field 2 and not clustered, a clustered secondary key is field 3
//     KeyFirst (keyfirst): control: the key is field 1 and a secondary key is field 3
//     DateSecond (datesecond): the table of FieldIndexTwo in corpus pull request 2321: the Date, its key, is field 2
// Cells Write_, on "LT FKS Second Row": FieldIndexTwo (write2): the Number of FieldIndex(2), then 1 is written through it in a used TryFunction;
//     BooleanByNumber (writebool): the same write through RR.Field(1), a Boolean. Readings: _number, _try, _after (Format(FR.Value, 0, 9)), _date (field 2).
// PREDICTED, not measured yet: the key fields in the order of the key, then the other fields by number, the FlowFilters and FlowFields last, as in a
//   platform table. So FieldIndex(2) of "LT FKS Second Row" is the Boolean, and a 1 written into it is Yes. The last one is weak: no cell has it.
// Not measured: KeyRef.FieldIndex, disabled and Removed fields, system fields.
// BC versions: 27, 28, 29 by CI
table 59266 "LT FIX Key Last"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; B; Integer) { }
        field(3; C; Integer) { }
    }

    keys
    {
        key(PK; C) { Clustered = true; }
    }
}

tableextension 59266 "LT FIX Key Last Ext" extends "LT FIX Key Last"
{
    fields
    {
        field(59266; "LT FIX Added"; Integer) { DataClassification = SystemMetadata; }
    }
}

table 59267 "LT FIX Two Keys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; B; Integer) { }
        field(3; C; Integer) { }
        field(4; D; Integer) { }
    }

    keys
    {
        key(PK; D, B) { Clustered = true; }
    }
}

table 59268 "LT FIX Declared Order"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(5; E; Integer) { }
        field(1; A; Integer) { }
        field(3; C; Integer) { }
        field(2; B; Integer) { }
    }

    keys
    {
        key(PK; C) { Clustered = true; }
    }
}

table 59269 "LT FIX Flow Fields"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; AFilter; Integer) { FieldClass = FlowFilter; }
        field(3; Rows; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT FIX Key Last" where(A = field(AFilter)));
        }
        field(4; D; Integer) { }
        field(5; E; Integer) { }
    }

    keys
    {
        key(PK; D) { Clustered = true; }
    }
}

table 59270 "LT FIX Clustered Second"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; B; Integer) { }
        field(3; C; Integer) { }
    }

    keys
    {
        key(PK; B) { Clustered = false; }
        key(ByC; C) { Clustered = true; }
    }
}

table 59271 "LT FIX Key First"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; B; Integer) { }
        field(3; C; Integer) { }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
        key(ByC; C) { }
    }
}

codeunit 59266 "LT FIX Field Index Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryAssign(var FR: FieldRef; X: Integer)
    begin
        FR.Value := X;
    end;

    local procedure CheckOrder(var RR: RecordRef; Cell: Text; FieldTotal: Text; Order: Text)
    var
        Observer: Codeunit "Probe Observer";
        Numbers: Text;
        I: Integer;
    begin
        for I := 1 to RR.FieldCount() do begin
            if I > 1 then
                Numbers += ',';
            Numbers += Format(RR.FieldIndex(I).Number(), 0, 9);
        end;
        Observer.Observe(Cell + '_count', Format(RR.FieldCount(), 0, 9));
        Observer.Observe(Cell + '_order', Numbers);
        Observer.Expect(Cell + '_count', FieldTotal);
        Observer.Expect(Cell + '_order', Order);
        Observer.Verify();
    end;

    local procedure CheckWrite(var RR: RecordRef; var FR: FieldRef; Cell: Text)
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
        X: Integer;
    begin
        X := 1;
        Observer.Observe(Cell + '_number', Format(FR.Number(), 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe(Cell + '_try', Format(Ok, 0, 9));
        Observer.Observe(Cell + '_after', Format(FR.Value, 0, 9));
        Observer.Observe(Cell + '_date', Format(RR.Field(2).Value, 0, 9));
        Observer.Expect(Cell + '_number', '1');
        Observer.Expect(Cell + '_try', 'true');
        Observer.Expect(Cell + '_after', 'true');
        Observer.Expect(Cell + '_date', '');
        Observer.Verify();
    end;

    // The key field is the last one; a field of a table extension.
    [Test]
    procedure Order_KeyLast()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Key Last");
        CheckOrder(RR, 'keylast', '4', '3,1,2,59266');
    end;

    // The same table opened as temporary.
    [Test]
    procedure Order_KeyLastTemporary()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Key Last", true);
        CheckOrder(RR, 'keylasttemp', '4', '3,1,2,59266');
    end;

    // The same table by RR.GetTable of a Record.
    [Test]
    procedure Order_KeyLastGetTable()
    var
        Row: Record "LT FIX Key Last";
        RR: RecordRef;
    begin
        RR.GetTable(Row);
        CheckOrder(RR, 'keylastgettable', '4', '3,1,2,59266');
    end;

    // The key has field 4 and then field 2.
    [Test]
    procedure Order_TwoKeys()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Two Keys");
        CheckOrder(RR, 'twokeys', '4', '4,2,1,3');
    end;

    // The fields are declared as 5, 1, 3, 2 and the key is field 3.
    [Test]
    procedure Order_DeclaredOrder()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Declared Order");
        CheckOrder(RR, 'declared', '4', '3,1,2,5');
    end;

    // Field 2 is a FlowFilter, field 3 a FlowField, and the key is field 4.
    [Test]
    procedure Order_FlowFields()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Flow Fields");
        CheckOrder(RR, 'flow', '5', '4,1,5,2,3');
    end;

    // The primary key is field 2 and not clustered, a clustered secondary key is field 3.
    [Test]
    procedure Order_ClusteredSecond()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Clustered Second");
        CheckOrder(RR, 'clustered', '3', '2,1,3');
    end;

    // Control: the key is field 1 and a secondary key is field 3.
    [Test]
    procedure Order_KeyFirst()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Key First");
        CheckOrder(RR, 'keyfirst', '3', '1,2,3');
    end;

    // The table of FieldIndexTwo in corpus pull request 2321: the Date, its key, is field 2.
    [Test]
    procedure Order_DateSecond()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FKS Second Row");
        CheckOrder(RR, 'datesecond', '5', '2,1,3,4,5');
    end;

    // 1 is written through FieldIndex(2) of a table whose Date, its key, is field 2.
    [Test]
    procedure Write_FieldIndexTwo()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"LT FKS Second Row");
        FR := RR.FieldIndex(2);
        CheckWrite(RR, FR, 'write2');
    end;

    // 1 is written into the Boolean, field 1, by its number.
    [Test]
    procedure Write_BooleanByNumber()
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"LT FKS Second Row");
        FR := RR.Field(1);
        CheckWrite(RR, FR, 'writebool');
    end;
}
