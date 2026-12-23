// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-fieldindex-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 81840 "LT FKS Second Row" of FvcIntegerIntoPkDateSteps.al;
//   own tables 59241, 59242, 59247, 59251, 59266 to 59274, 59286 to 59289
//   and 59292, and tables 59297 to 59299, 59301 and 59302,
//   tableextensions 59266, 59273 to 59275, 59286 to 59291 and 59297 to 59301, one of them of "Entry/Exit Point" (282) of the Base Application; tableextensions 59293 to 59296 in FieldIndexKeyOrderExt1.al to FieldIndexKeyOrderExt3.al; test codeunit 59266. Order_DateSecond and the Write_ tests use table 81840 of the other file
// local object: the place of the primary key among the fields is what the cells need.
// Probe (AL Runner issues 9264 and 10886): which field is RecordRef.FieldIndex(n) in a table of an app whose primary key is not its first field? Platform tables list
//   the key fields first (datatypes/system/data-type/W6SessionTimeZone.al), and the FlowFilters and FlowFields last (datatypes/recordref/data-type/CustomReportLayoutColumns.al).
//   FieldIndexTwo of corpus pull request 2321 wrote an Integer through FieldIndex(2) of "LT FKS Second Row" and the write did not fail.
// Cells Order_<cell>, <key> in brackets. Each reads FieldCount (<key>_count) and the Number of FieldIndex(1) to FieldIndex(FieldCount), joined by commas (<key>_order):
//     KeyLast (keylast): the key field is the last one; a field of a table extension
//     KeyLastTemporary (keylasttemp): the same table opened as temporary
//     KeyLastGetTable (keylastgettable): the same table by RR.GetTable of a Record
//     TableTypeTemporary (tabletypetemp): a table with TableType = Temporary whose key is its last field, fields 1 to 3, opened by
//       RR.Open(id), without the temporary flag
//     TableTypeTemporaryFlag (tabletypetempflag): the same table opened by RR.Open(id, true)
//     TableTypeTemporaryGetTable (tabletypetempgettable): the same table by RR.GetTable of a Record
//     TableTypeCRM, TableTypeCDS (tt_<type>): tables of that TableType, fields declared 3, 1, 2 with the key field 2 (a Guid), opened by
//       RR.Open(id, true) with no table connection; TableTypeNormal (tt_normal) is the control with TableType = Normal stated. TableType
//       ExternalSQL, Exchange and MicrosoftGraph are not here: the compiler refuses them in a cloud app (AL0447)
//     TwoKeys (twokeys): the key has field 4 and then field 2
//     DeclaredOrder (declared): the fields are declared as 5, 1, 3, 2 and the key is field 3
//     FlowFields (flow): field 2 is a FlowFilter, field 3 a FlowField, and the key is field 4
//     ClusteredSecond (clustered): the primary key is field 2 and not clustered, a clustered secondary key is field 3
//     KeyFirst (keyfirst): control: the key is field 1 and a secondary key is field 3
//     FlowDeclared (flowdeclared): the key is field 1; field 7, the FlowFields 6 and 3 and the FlowFilters 5 and 2 are declared out of order: 7, 6, 5, 1, 3, 2
//     ExtensionDeclared (extdeclared): a table with field 59275 and a table extension that declares 59274 and then 59273
//     TwoExtensions (twoexts): a table with two table extensions, the first adds field 59274 and the second 59273
//     ThreeKeys (threekeys): five fields; the key has field 4, then field 1, then field 3
//     ThreeExtensions (threeexts): a table with three table extensions whose ids, places in this file, names and field numbers each give another order:
//       id 59288, "Ext B", field 59287; then id 59286, "Ext C", field 59286; then id 59287, "Ext A", field 59288
//     ThreeFiles (threefiles): a table with four table extensions in three files; the files and the place in them, the ids, names and field numbers each give another
//       order: FieldIndexKeyOrderExt1.al has id 59296, "Ext D", field 59297 and then id 59294, "Ext C", field 59296; Ext2.al id 59295, "Ext A", field 59299; Ext3.al id 59293, "Ext B", field 59298
//     ExtensionFlow (extflow): a table with the key 1, a FlowFilter 2, a FlowField 3 and a field 4; its extension declares the FlowField 59293, the FlowFilter 59292,
//       the FlowField 59291, the FlowFilter 59290 and the field 59289
//     ExtensionOfOtherApp (otherapp): "Entry/Exit Point" of the Base Application, with the fields 1 (the key) and 2; an extension of this app declares 59295 and
//       then 59294
//     ExtensionKey (extkey): the key is field 3 of 1 to 3; an extension adds field 59296 and a key on it
//     DateSecond (datesecond): the table of FieldIndexTwo in corpus pull request 2321: the Date, its key, is field 2
//     ProcedureExtensionTemporary, KeyExtensionTemporary, ProcedureExtensionCRM, ProcedureExtensionNormal (procexttemp, keyexttemp,
//       procextcrm, procextnormal) and KeyExtensionCRM (keyextcrm): tables of three TableTypes with the fields 1 to 3 and the key 3, each with an extension that declares no
//       field: a procedure, or a key on field 2
//   GetTableTemporary: RR.GetTable of a temporary variable of "LT FIX TT Crm" and of "LT FIX Table Type Temp"; GetTableNoConnection and
//     GetTableTestConnection: of a plain variable of the CRM table, without a table connection and with the default CRM test connection;
//     VariantGetTable*: the record passed in a Variant; *NotDefaultConnection: the test connection registered, not set as default.
// Cells Write_, on "LT FKS Second Row": FieldIndexTwo (write2): the Number of FieldIndex(2), then 1 is written through it in a used TryFunction;
//     BooleanByNumber (writebool): the same write through RR.Field(1), a Boolean. Readings: _number, _try, _after (Format(FR.Value, 0, 9)), _date (field 2).
// MEASURED in run 51057980778, the same on 27.5, 28.5 and 29.0: the key fields in the order of the key, then the other fields in the order they are
//   declared (not by number), then the FlowFilters, then the FlowFields, each in the declared order (FlowDeclared: 1, 7, 5, 2, 6, 3). The fields of table
//   extensions follow those of the table: ExtensionDeclared 1, 59275, 59274, 59273; TwoExtensions 1, 59274, 59273; ThreeExtensions 1, 59287, 59286,
//   59288, so the extensions of one file by their place in it (by id 59286, 59288, 59287, by name 59288, 59287, 59286, by number 59286, 59287, 59288).
//   ThreeKeys 4, 1, 3, 2, 5 (the order of the key); ExtensionFlow 1, 4, 59289, 2, 59292, 59290, 3, 59293, 59291 (the fields, the FlowFilters and the FlowFields
//   of the table and its extension together, those of the table first in each); ExtensionOfOtherApp 1, 2, 59295, 59294; ExtensionKey 3, 1, 2, 59296 (the first
//   key stays the primary key of the table).
//   FieldIndex(2) of "LT FKS Second Row" is the Boolean, and a 1 written into it is Yes.
//   ThreeFiles 1, 59297, 59296, 59299, 59298, so by the name of the file and then the place in it (by id 59298, 59296, 59299,
//   59297, by the name of the extension 59299, 59298, 59296, 59297, by number 59296, 59297, 59298, 59299).
//   A TableType does not change the order: TableTypeTemporary, TableTypeTemporaryFlag and TableTypeTemporaryGetTable give 3, 1, 2, and
//   TableTypeCRM, TableTypeCDS and TableTypeNormal 2, 3, 1: the key first.
// MEASURED by a run of corpus pull request 2479, the same on 27.5, 28.5 and 29.0: every extension cell without a field and every GetTable cell added for runner pull
//   request 10899 as written here. An extension without a field leaves the order unchanged, also a key-only one on a CRM table. A CRM record
//   needs a default table connection for RR.GetTable and also for the assignment to a local or global Variant or a by-value Variant parameter
//   (the called procedure does not run); without one it raises Argument, as does GetTable of a Variant filled while a connection was
//   registered. A registered connection that is not the default does not count.
// The target of the assignment is a `var` Variant parameter (TryAssignCrm) in Order_TableTypeCRM_VariantGetTableNoConnection_RaisesAtAssignment,
//   and in the TestConnection and NotDefaultConnection cells that share its helper.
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

table 59241 "LT FIX Table Type Temp"
{
    TableType = Temporary;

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

table 59242 "LT FIX TT Crm"
{
    TableType = CRM;

    fields
    {
        field(3; C; Integer) { }
        field(1; A; Integer) { }
        field(2; K; Guid) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 59247 "LT FIX TT Cds"
{
    TableType = CDS;

    fields
    {
        field(3; C; Integer) { }
        field(1; A; Integer) { }
        field(2; K; Guid) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 59251 "LT FIX TT Normal"
{
    TableType = Normal;

    fields
    {
        field(3; C; Integer) { }
        field(1; A; Integer) { }
        field(2; K; Guid) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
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

table 59272 "LT FIX Flow Declared"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(7; G; Integer) { }
        field(6; RowsLate; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT FIX Key First");
        }
        field(5; LateFilter; Integer) { FieldClass = FlowFilter; }
        field(1; A; Integer) { }
        field(3; RowsEarly; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT FIX Key First");
        }
        field(2; EarlyFilter; Integer) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}

table 59273 "LT FIX Ext Declared"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(59275; Z; Integer) { }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}

tableextension 59273 "LT FIX Ext Declared Ext" extends "LT FIX Ext Declared"
{
    fields
    {
        field(59274; "LT FIX Late"; Integer) { DataClassification = SystemMetadata; }
        field(59273; "LT FIX Early"; Integer) { DataClassification = SystemMetadata; }
    }
}

table 59274 "LT FIX Two Exts"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}

tableextension 59274 "LT FIX Two Exts First" extends "LT FIX Two Exts"
{
    fields
    {
        field(59274; "LT FIX Second No"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 59275 "LT FIX Two Exts Second" extends "LT FIX Two Exts"
{
    fields
    {
        field(59273; "LT FIX First No"; Integer) { DataClassification = SystemMetadata; }
    }
}

table 59286 "LT FIX Three Keys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; B; Integer) { }
        field(3; C; Integer) { }
        field(4; D; Integer) { }
        field(5; E; Integer) { }
    }

    keys
    {
        key(PK; D, A, C) { Clustered = true; }
    }
}

table 59287 "LT FIX Three Exts"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}

// The highest id is the first in the file, and the name that sorts first is the last one.
tableextension 59288 "LT FIX Three Exts Ext B" extends "LT FIX Three Exts"
{
    fields
    {
        field(59287; "LT FIX Of Ext B"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 59286 "LT FIX Three Exts Ext C" extends "LT FIX Three Exts"
{
    fields
    {
        field(59286; "LT FIX Of Ext C"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 59287 "LT FIX Three Exts Ext A" extends "LT FIX Three Exts"
{
    fields
    {
        field(59288; "LT FIX Of Ext A"; Integer) { DataClassification = SystemMetadata; }
    }
}

table 59292 "LT FIX Files"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}

table 59288 "LT FIX Ext Flow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; AFilter; Integer) { FieldClass = FlowFilter; }
        field(3; Rows; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT FIX Key First");
        }
        field(4; D; Integer) { }
    }

    keys
    {
        key(PK; A) { Clustered = true; }
    }
}

tableextension 59289 "LT FIX Ext Flow Ext" extends "LT FIX Ext Flow"
{
    fields
    {
        field(59293; "LT FIX Ext Rows B"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT FIX Key First");
        }
        field(59292; "LT FIX Ext Filter B"; Integer) { FieldClass = FlowFilter; }
        field(59291; "LT FIX Ext Rows A"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT FIX Key First");
        }
        field(59290; "LT FIX Ext Filter A"; Integer) { FieldClass = FlowFilter; }
        field(59289; "LT FIX Ext Plain"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 59290 "LT FIX Entry Exit Ext" extends "Entry/Exit Point"
{
    fields
    {
        field(59295; "LT FIX Other App B"; Integer) { DataClassification = SystemMetadata; }
        field(59294; "LT FIX Other App A"; Integer) { DataClassification = SystemMetadata; }
    }
}

table 59289 "LT FIX Ext Key"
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

tableextension 59291 "LT FIX Ext Key Ext" extends "LT FIX Ext Key"
{
    fields
    {
        field(59296; "LT FIX Keyed"; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(LTFIXByKeyed; "LT FIX Keyed") { }
    }
}

// An extension that declares no field: only a procedure, or only a key on a field of the table.
table 59297 "LT FIX Proc Temp"
{
    TableType = Temporary;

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

tableextension 59297 "LT FIX Proc Temp Ext" extends "LT FIX Proc Temp"
{
    procedure "LT FIX59297"(): Integer
    begin
        exit(C);
    end;
}

table 59298 "LT FIX Key Temp"
{
    TableType = Temporary;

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

tableextension 59298 "LT FIX Key Temp Ext" extends "LT FIX Key Temp"
{
    keys
    {
        key(LTFIXByB; B) { }
    }
}

table 59299 "LT FIX Proc Crm"
{
    TableType = CRM;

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

tableextension 59299 "LT FIX Proc Crm Ext" extends "LT FIX Proc Crm"
{
    procedure "LT FIX59299"(): Integer
    begin
        exit(C);
    end;
}

table 59301 "LT FIX Key Crm"
{
    TableType = CRM;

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

tableextension 59301 "LT FIX Key Crm Ext" extends "LT FIX Key Crm"
{
    keys
    {
        key(LTFIXByB; B) { }
    }
}

table 59302 "LT FIX Proc Normal"
{
    TableType = Normal;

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

tableextension 59300 "LT FIX Proc Normal Ext" extends "LT FIX Proc Normal"
{
    procedure "LT FIX59300"(): Integer
    begin
        exit(C);
    end;
}

codeunit 59266 "LT FIX Field Index Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalHolder: Variant;
        CalleeRan: Boolean;

    [TryFunction]
    local procedure TryAssign(var FR: FieldRef; X: Integer)
    begin
        FR.Value := X;
    end;

    // A refused open is a reading of its own: the error code and text are the failure message.
    local procedure OpenTemporary(var RR: RecordRef; TableNo: Integer)
    begin
        if not TryOpenTemporary(RR, TableNo) then
            Error('open refused: %1 | %2', GetLastErrorCode(), GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryOpenTemporary(var RR: RecordRef; TableNo: Integer)
    begin
        RR.Open(TableNo, true);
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
        CheckOrder(RR, 'declared', '4', '3,5,1,2');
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

    // Two FlowFields and two FlowFilters declared out of order; the key is field 1.
    [Test]
    procedure Order_FlowDeclared()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Flow Declared");
        CheckOrder(RR, 'flowdeclared', '6', '1,7,5,2,6,3');
    end;

    // A table extension declares field 59274 before 59273, the table has field 59275.
    [Test]
    procedure Order_ExtensionDeclared()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Ext Declared");
        CheckOrder(RR, 'extdeclared', '4', '1,59275,59274,59273');
    end;

    // Two table extensions: the one with the lower id adds the field with the higher number.
    [Test]
    procedure Order_TwoExtensions()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Two Exts");
        CheckOrder(RR, 'twoexts', '3', '1,59274,59273');
    end;

    // The key has field 4, then field 1, then field 3, of five fields.
    [Test]
    procedure Order_ThreeKeys()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Three Keys");
        CheckOrder(RR, 'threekeys', '5', '4,1,3,2,5');
    end;

    // Three table extensions whose ids, places in the file, names and field numbers each give another order.
    [Test]
    procedure Order_ThreeExtensions()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Three Exts");
        CheckOrder(RR, 'threeexts', '4', '1,59287,59286,59288');
    end;

    // Four table extensions in three files; the first file has two of them, the higher id first.
    [Test]
    procedure Order_ThreeFiles()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Files");
        CheckOrder(RR, 'threefiles', '5', '1,59297,59296,59299,59298');
    end;

    // A table extension adds two FlowFields, two FlowFilters and a field, by descending number, to a table that has each of them.
    [Test]
    procedure Order_ExtensionFlow()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Ext Flow");
        CheckOrder(RR, 'extflow', '9', '1,4,59289,2,59292,59290,3,59293,59291');
    end;

    // A table of the Base Application; an extension of this app declares two fields by descending number.
    [Test]
    procedure Order_ExtensionOfOtherApp()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"Entry/Exit Point");
        CheckOrder(RR, 'otherapp', '4', '1,2,59295,59294');
    end;

    // The key is field 3; an extension adds a field and a key on it.
    [Test]
    procedure Order_ExtensionKey()
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Ext Key");
        CheckOrder(RR, 'extkey', '4', '3,1,2,59296');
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

    // A table with TableType = Temporary whose key is its last field, opened without the temporary flag: the table property alone.
    [Test]
    procedure Order_TableTypeTemporary()
    // CLAIM: A table with TableType = Temporary, opened without the temporary flag, orders the key field 3 first, then the declared order:
    //   3, 1, 2.
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Table Type Temp");
        CheckOrder(RR, 'tabletypetemp', '3', '3,1,2');
    end;

    // The same table opened with the temporary flag, as KeyLastTemporary opens a normal table.
    [Test]
    procedure Order_TableTypeTemporaryFlag()
    // CLAIM: The same table opened by RR.Open(id, true) gives the same order.
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"LT FIX Table Type Temp", true);
        CheckOrder(RR, 'tabletypetempflag', '3', '3,1,2');
    end;

    // The same table by RR.GetTable of a Record variable, as KeyLastGetTable.
    [Test]
    procedure Order_TableTypeTemporaryGetTable()
    // CLAIM: The same table reached by RR.GetTable of a Record variable gives the same order.
    var
        Row: Record "LT FIX Table Type Temp";
        RR: RecordRef;
    begin
        RR.GetTable(Row);
        CheckOrder(RR, 'tabletypetempgettable', '3', '3,1,2');
    end;

    [Test]
    procedure Order_TableTypeCRM()
    // CLAIM: A table with TableType = CRM, fields declared 3, 1, 2, key 2, opened as temporary: the key first, then the declared order.
    var
        RR: RecordRef;
    begin
        OpenTemporary(RR, Database::"LT FIX TT Crm");
        CheckOrder(RR, 'tt_crm', '3', '2,3,1');
    end;

    [Test]
    procedure Order_TableTypeCDS()
    // CLAIM: A table with TableType = CDS, fields declared 3, 1, 2, key 2, opened as temporary: the key first, then the declared order.
    var
        RR: RecordRef;
    begin
        OpenTemporary(RR, Database::"LT FIX TT Cds");
        CheckOrder(RR, 'tt_cds', '3', '2,3,1');
    end;

    [Test]
    procedure Order_TableTypeNormal()
    // CLAIM: Control: a table with TableType = Normal stated, fields declared 3, 1, 2, key 2: the key first, then the declared order.
    var
        RR: RecordRef;
    begin
        OpenTemporary(RR, Database::"LT FIX TT Normal");
        CheckOrder(RR, 'tt_normal', '3', '2,3,1');
    end;

    [Test]
    procedure Order_ProcedureExtensionTemporary_KeyFirst()
    // CLAIM: A TableType = Temporary table with an extension of only a procedure: the key field first, then the declared order.
    var
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FIX Proc Temp");
        CheckOrder(RR, 'procexttemp', '3', '3,1,2');
    end;

    [Test]
    procedure Order_KeyExtensionTemporary_KeyFirst()
    // CLAIM: The same with an extension of only a key on field 2: the primary key stays first.
    var
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FIX Key Temp");
        CheckOrder(RR, 'keyexttemp', '3', '3,1,2');
    end;

    [Test]
    procedure Order_ProcedureExtensionCRM_KeyFirst()
    // CLAIM: A TableType = CRM table with an extension of only a procedure, opened as temporary: the same order.
    var
        RR: RecordRef;
    begin
        Initialize();
        OpenTemporary(RR, Database::"LT FIX Proc Crm");
        CheckOrder(RR, 'procextcrm', '3', '3,1,2');
    end;

    [Test]
    procedure Order_KeyExtensionCRM_KeyFirst()
    // CLAIM: A TableType = CRM table with an extension of only a key on field 2, opened as temporary: the primary key stays first.
    var
        RR: RecordRef;
    begin
        Initialize();
        OpenTemporary(RR, Database::"LT FIX Key Crm");
        CheckOrder(RR, 'keyextcrm', '3', '3,1,2');
    end;

    [Test]
    procedure Order_ProcedureExtensionNormal_KeyFirst()
    // CLAIM: Control: a TableType = Normal table with an extension of only a procedure: the same order.
    var
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FIX Proc Normal");
        CheckOrder(RR, 'procextnormal', '3', '3,1,2');
    end;

    [Test]
    procedure Order_TableTypeCRM_GetTableTemporary_KeyFirst()
    // CLAIM: RR.GetTable of a temporary variable of the CRM table: the order of RR.Open(id, true).
    var
        Row: Record "LT FIX TT Crm" temporary;
        RR: RecordRef;
    begin
        Initialize();
        RR.GetTable(Row);
        CheckOrder(RR, 'tt_crm_gettabletemp', '3', '2,3,1');
    end;

    [Test]
    procedure Order_TableTypeTemporary_GetTableTemporary_KeyFirst()
    // CLAIM: RR.GetTable of a temporary variable of the TableType = Temporary table: the order of RR.Open(id, true).
    var
        Row: Record "LT FIX Table Type Temp" temporary;
        RR: RecordRef;
    begin
        Initialize();
        RR.GetTable(Row);
        CheckOrder(RR, 'tabletypetemp_gettabletemp', '3', '3,1,2');
    end;

    [Test]
    procedure Order_TableTypeCRM_GetTableNoConnection_RaisesArgument()
    // CLAIM: RR.GetTable of a plain variable of the CRM table, no table connection registered: raises that one must be registered.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveCrmGetTable(Observer);
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('error|code', 'Argument');
        Observer.Expect('count', '');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_GetTableTestConnection_KeyFirst()
    // CLAIM: The same with the CRM test connection ('@@test@@') registered and set as default: three fields, the key first (2, 3, 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RegisterTableConnection(TableConnectionType::CRM, 'LTFIX', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTFIX');
        ObserveCrmGetTable(Observer);
        UnregisterTableConnection(TableConnectionType::CRM, 'LTFIX');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('count', '3');
        Observer.Expect('order', '2,3,1');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_VariantGetTableNoConnection_RaisesAtAssignment()
    // CLAIM: A Variant cannot take the CRM record without a table connection: the assignment raises Argument, and GetTable of the Variant
    //   then raises NotInitialized.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveCrmVariantGetTable(Observer);
        Observer.Expect('assigned', 'No');
        Observer.Expect('assign error|text', 'Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('assign error|code', 'Argument');
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('error|code', 'NotInitialized');
        Observer.Expect('count', '');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_VariantGetTableTestConnection_KeyFirst()
    // CLAIM: With the default CRM test connection the Variant takes the record and RR.GetTable(V) gives three fields, the key first (2, 3,
    //   1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RegisterTableConnection(TableConnectionType::CRM, 'LTFIX', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTFIX');
        ObserveCrmVariantGetTable(Observer);
        UnregisterTableConnection(TableConnectionType::CRM, 'LTFIX');
        Observer.Expect('assigned', 'Yes');
        Observer.Expect('assign error|text', '');
        Observer.Expect('assign error|code', '');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('count', '3');
        Observer.Expect('order', '2,3,1');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_GetTableNotDefaultConnection_RaisesArgument()
    // CLAIM: A CRM test connection that is registered but not the default does not count: RR.GetTable of a plain variable raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RegisterTableConnection(TableConnectionType::CRM, 'LTFIX', '@@test@@');
        ObserveCrmGetTable(Observer);
        UnregisterTableConnection(TableConnectionType::CRM, 'LTFIX');
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('error|code', 'Argument');
        Observer.Expect('count', '');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_VariantGetTableNotDefaultConnection_RaisesAtAssignment()
    // CLAIM: The same through a Variant: the assignment raises Argument, and GetTable then raises NotInitialized.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RegisterTableConnection(TableConnectionType::CRM, 'LTFIX', '@@test@@');
        ObserveCrmVariantGetTable(Observer);
        UnregisterTableConnection(TableConnectionType::CRM, 'LTFIX');
        Observer.Expect('assigned', 'No');
        Observer.Expect('assign error|text', 'Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('assign error|code', 'Argument');
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('error|code', 'NotInitialized');
        Observer.Expect('count', '');
        Observer.Expect('order', '');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_LocalVariantAssignNoConnection_RaisesArgument()
    // CLAIM: The CRM record assigned to a local Variant in the same procedure, no table connection: the assignment raises Argument.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FIX TT Crm";
        Holder: Variant;
    begin
        Initialize();
        ClearLastError();
        asserterror begin
            Holder := Row;
            Error('ran');
        end;
        Observer.Observe('reading', Outcome());
        Observer.Expect('reading', 'No | Argument | Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_GlobalVariantAssignNoConnection_RaisesArgument()
    // CLAIM: The same into a global Variant.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FIX TT Crm";
    begin
        Initialize();
        ClearLastError();
        asserterror begin
            GlobalHolder := Row;
            Error('ran');
        end;
        Observer.Observe('reading', Outcome());
        Observer.Expect('reading', 'No | Argument | Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_VariantByValueNoConnection_RaisesArgumentBeforeCallee()
    // CLAIM: The CRM record passed to a by-value Variant parameter, no table connection: raises Argument, and the called procedure does not run.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FIX TT Crm";
    begin
        Initialize();
        CalleeRan := false;
        ClearLastError();
        asserterror begin
            TakeByValue(Row);
            Error('ran');
        end;
        Observer.Observe('reading', 'callee ran=' + Format(CalleeRan) + ' | ' + CodeAndText());
        Observer.Expect('reading', 'callee ran=No | Argument | Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure Order_TableTypeCRM_VariantGetTableAfterUnregister_RaisesArgument()
    // CLAIM: A Variant filled with the default test connection, the connection unregistered, then RR.GetTable(V): raises Argument.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FIX TT Crm";
        Holder: Variant;
        RR: RecordRef;
    begin
        Initialize();
        RegisterTableConnection(TableConnectionType::CRM, 'LTFIX', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTFIX');
        Holder := Row;
        UnregisterTableConnection(TableConnectionType::CRM, 'LTFIX');
        ClearLastError();
        asserterror begin
            RR.GetTable(Holder);
            Error('ran');
        end;
        Observer.Observe('reading', Outcome());
        Observer.Expect('reading', 'No | Argument | Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    // "Yes" when the call returned, else "No | code | text".
    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = 'ran' then
            exit('Yes');
        exit('No | ' + CodeAndText());
    end;

    local procedure CodeAndText(): Text
    begin
        exit(GetLastErrorCode() + ' | ' + GetLastErrorText());
    end;

    local procedure TakeByValue(Holder: Variant)
    begin
        CalleeRan := true;
    end;

    // A connection left by an aborted test is dropped.
    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTFIX') then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTFIX');
        ClearLastError();
    end;

    local procedure ObserveCrmGetTable(var Observer: Codeunit "Probe Observer")
    var
        FieldTotal: Text;
        Numbers: Text;
    begin
        Observer.Observe('ok', Format(TryReadCrmOrder(FieldTotal, Numbers)));
        Observer.ObserveError('error');
        Observer.Observe('count', FieldTotal);
        Observer.Observe('order', Numbers);
    end;

    [TryFunction]
    local procedure TryReadCrmOrder(var FieldTotal: Text; var Numbers: Text)
    var
        Row: Record "LT FIX TT Crm";
        RR: RecordRef;
        I: Integer;
    begin
        RR.GetTable(Row);
        FieldTotal := Format(RR.FieldCount(), 0, 9);
        for I := 1 to RR.FieldCount() do begin
            if I > 1 then
                Numbers += ',';
            Numbers += Format(RR.FieldIndex(I).Number(), 0, 9);
        end;
    end;

    // The assignment and the GetTable are observed apart.
    local procedure ObserveCrmVariantGetTable(var Observer: Codeunit "Probe Observer")
    var
        Holder: Variant;
        FieldTotal: Text;
        Numbers: Text;
    begin
        Observer.Observe('assigned', Format(TryAssignCrm(Holder)));
        Observer.ObserveError('assign error');
        Observer.Observe('ok', Format(TryReadVariantOrder(Holder, FieldTotal, Numbers)));
        Observer.ObserveError('error');
        Observer.Observe('count', FieldTotal);
        Observer.Observe('order', Numbers);
    end;

    [TryFunction]
    local procedure TryAssignCrm(var Holder: Variant)
    var
        Row: Record "LT FIX TT Crm";
    begin
        Holder := Row;
    end;

    [TryFunction]
    local procedure TryReadVariantOrder(var Holder: Variant; var FieldTotal: Text; var Numbers: Text)
    var
        RR: RecordRef;
        I: Integer;
    begin
        RR.GetTable(Holder);
        FieldTotal := Format(RR.FieldCount(), 0, 9);
        for I := 1 to RR.FieldCount() do begin
            if I > 1 then
                Numbers += ',';
            Numbers += Format(RR.FieldIndex(I).Number(), 0, 9);
        end;
    end;
}
