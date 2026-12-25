// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the page shape is under test (page properties, header controls, a page extension), over a table with that shape.
// Probe: CurrPage.Update(false) from a header control's OnValidate on a list page shaped like the Base Application price lists (al-runner issue 6924).
// Object ids 64304 to 64338 (tables 64304, 64306, 64308, tableextension 64305, codeunits 64307 and 64334 to 64338, pages 64314 to 64318, pageextensions 64324 to 64327).
// BC versions: 27, 28, 29
// Measured (BC 28.5 standalone; the CI run of this file's pull request is the evidence for 27.5, 28.5 and 29.0): a List page with SaveValues, DataCaptionExpression,
//   OnInit, an OnOpenPage that calls its SetRecFilters procedure (which ends with CurrPage.Update(false)), two system parts, an action, own integration events and
//   Editable and Enabled expressions, over a table with a primary key of five fields. Two header controls set filters in filter group 0 on two primary-key
//   fields (Sales Type, Item No.). A last header control (of a page extension in variants A to D, of the page itself in variant O) saves the record, calls
//   SetRecFilters and sets one of six kinds of filters. Variants: A the extension sets Visible = true on a base control, B Editable = false, C no modify,
//   D no modify and no OnOpenPage trigger in the extension, O no extension. Filter kinds: OnlyValid (filter group 2, '..W' on Starting Date, a key field, and
//   ''|W..' on Ending Date, after the base procedure), KStart (only the Starting Date filter), KEnd (only the Ending Date filter), KGroup0 (both in filter
//   group 0), KBefore (both in group 2, before the base procedure), KPrice (group 2, Unit Price = 10). Scenarios: the first row of the item leaves, the last
//   row leaves, the row stays, no row stays, the one row stays, the control is set back to false, no filter control set before.
//   Under KStart the first row, one row of item I2 and the first row of the table stay; under KEnd the last row of item I1 stays and item I2 keeps its other row.
//   Each test asserts the trigger log (C = OnAfterGetCurrRecord, A = the OnValidate with the filters that stand), the row the page stands on after each
//   step, First(), the rows and Next() twice. Rows (Tag item type start end price): W0 I0 all -30 -20 5; X0 I1 customer -20 none 5; R1 I1 all -10 -5 5; R2 I1 all -3 none 10;
//   R3 I1 all -1 +5 10; R4 I1 all +5 none 5; Q1 I2 all -10 -5 5; Q2 I2 all +3 none 5; T1 I3 all -2 none 10 (dates as days from the work date).
// Not measured: Card, Worksheet and other page types; Update(true); a TestPage opened with OpenNew; page parts with a source table; two page extensions;
//   an extension of another app; other sort orders; BC versions before 27.

table 64304 "LT SQ Price"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { }
        field(2; "Sales Type"; Option) { OptionMembers = Customer,"Customer Price Group","All Customers",Campaign; }
        field(3; "Sales Code"; Code[20]) { }
        field(4; "Starting Date"; Date) { }
        field(5; "Unit Price"; Decimal) { }
        field(6; "Ending Date"; Date) { }
        field(7; "Minimum Quantity"; Decimal) { }
        field(8; Tag; Code[10]) { }
    }
    keys
    {
        key(PK; "Item No.", "Sales Type", "Sales Code", "Starting Date", "Minimum Quantity") { Clustered = true; }
    }
}

tableextension 64305 "LT SQ Price Ext" extends "LT SQ Price"
{
    fields
    {
        field(64305; "LT SQ Extra A"; Decimal) { DataClassification = SystemMetadata; }
        field(64306; "LT SQ Extra B"; Boolean) { DataClassification = SystemMetadata; }
    }
}

table 64306 "LT SQ Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Line; Text[250]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 64308 "LT SQ Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 64307 "LT SQ Log Mgt"
{
    procedure Add(Value: Text)
    var
        Log: Record "LT SQ Log";
    begin
        Log.Line := CopyStr(Value, 1, 250);
        Log.Insert();
    end;

    procedure Take() Result: Text
    var
        Log: Record "LT SQ Log";
    begin
        if Log.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Log.Line;
            until Log.Next() = 0;
        Log.DeleteAll();
    end;

    procedure Clear()
    var
        Log: Record "LT SQ Log";
    begin
        Log.DeleteAll();
    end;

    // Rows in key order. W = WorkDate. W0 I0 expired; X0 I1 Customer C1; R1 I1 expired, R2 and R3 valid, R4 future; Q1 I2 expired,
    // Q2 I2 future; T1 I3 valid. Unit Price 10 on R2, R3 and T1, else 5.
    procedure Seed()
    var
        Price: Record "LT SQ Price";
        Item: Record "LT SQ Item";
        ItemNo: Text;
    begin
        Price.DeleteAll();
        Item.DeleteAll();
        foreach ItemNo in 'I0,I1,I2,I3'.Split(',') do begin
            Item."No." := CopyStr(ItemNo, 1, 20);
            Item.Insert();
        end;
        AddRow('W0', 'I0', 2, '', -30, -20, 5);
        AddRow('X0', 'I1', 0, 'C1', -20, 0, 5);
        AddRow('R1', 'I1', 2, '', -10, -5, 5);
        AddRow('R2', 'I1', 2, '', -3, 0, 10);
        AddRow('R3', 'I1', 2, '', -1, 5, 10);
        AddRow('R4', 'I1', 2, '', 5, 0, 5);
        AddRow('Q1', 'I2', 2, '', -10, -5, 5);
        AddRow('Q2', 'I2', 2, '', 3, 0, 5);
        AddRow('T1', 'I3', 2, '', -2, 0, 10);
    end;

    local procedure AddRow(Tag: Code[10]; ItemNo: Code[20]; SalesType: Integer; SalesCode: Code[20]; StartOffset: Integer; EndOffset: Integer; UnitPrice: Decimal)
    var
        Price: Record "LT SQ Price";
    begin
        Price.Tag := Tag;
        Price."Item No." := ItemNo;
        Price."Sales Type" := SalesType;
        Price."Sales Code" := SalesCode;
        Price."Starting Date" := WorkDate() + StartOffset;
        if EndOffset <> 0 then
            Price."Ending Date" := WorkDate() + EndOffset;
        Price."Unit Price" := UnitPrice;
        Price.Insert();
    end;
}

// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Object ids 83170 to 83200 (this file and the other SqProp files).
// local object: a page shape is under test (one page property or control property per page), over a table with that shape.
// Probe: which page and control properties change the row a list page stands on after a header control's OnValidate calls
//   CurrPage.Update(false) (al-runner issue 6924). Each test asserts the whole observation in one Expect line.
// Area of this matrix: (1) own list pages of the base shape plus one property (InsertAllowed, Editable and MultipleNewLines false/true,
//   and one property per family that shows no difference from the base shape: ODataKeyFields, ShowFilter, an OnLookup trigger,
//   a hidden group, actions with a Visible expression, a Style expression, all of them together with the control in a page extension),
//   OpenView and OpenEdit, four rows-standing scenarios; (2) the Base Application pages Sales Prices and Sales Line Discounts.
// BC versions: 27, 28, 29
// Not measured: a page extension on the Base Application pages; other page types; Update(true); a TestPage opened with OpenNew.
table 83170 "LT SQ2 Price"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { }
        field(2; "Sales Type"; Option) { OptionMembers = Customer,"Customer Price Group","All Customers",Campaign; }
        field(3; "Sales Code"; Code[20]) { }
        field(4; "Starting Date"; Date) { }
        field(5; "Unit Price"; Decimal) { }
        field(6; "Ending Date"; Date) { }
        field(7; "Minimum Quantity"; Decimal) { }
        field(8; Tag; Code[10]) { }
    }
    keys
    {
        key(PK; "Item No.", "Sales Type", "Sales Code", "Starting Date", "Minimum Quantity") { Clustered = true; }
    }
}

table 83172 "LT SQ2 Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: the log lives in memory (a write inside a TryFunction is an error) and every test clears it first (Seed).
codeunit 83171 "LT SQ2 Log Mgt"
{
    // The log lives in memory: a database write inside a TryFunction is an error on BC.
    SingleInstance = true;

    var
        Lines: Text;

    procedure Add(Value: Text)
    begin
        if Lines <> '' then
            Lines += ';';
        Lines += CopyStr(Value, 1, 250);
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;

    // Rows in key order. X0 I1 Customer C1; R1 I1 expired, R2 and R3 valid, R4 future; Q1 I2 expired, Q2 I2 future.
    procedure Seed()
    var
        Price: Record "LT SQ2 Price";
        Item: Record "LT SQ2 Item";
        ItemNo: Text;
    begin
        Lines := '';
        Price.DeleteAll();
        Item.DeleteAll();
        foreach ItemNo in 'I1,I2'.Split(',') do begin
            Item."No." := CopyStr(ItemNo, 1, 20);
            Item.Insert();
        end;
        AddRow('X0', 'I1', 0, 'C1', -20, 0, 5);
        AddRow('R1', 'I1', 2, '', -10, -5, 5);
        AddRow('R2', 'I1', 2, '', -3, 0, 10);
        AddRow('R3', 'I1', 2, '', -1, 5, 10);
        AddRow('R4', 'I1', 2, '', 5, 0, 5);
        AddRow('Q1', 'I2', 2, '', -10, -5, 5);
        AddRow('Q2', 'I2', 2, '', 3, 0, 5);
    end;

    local procedure AddRow(Tag: Code[10]; ItemNo: Code[20]; SalesType: Integer; SalesCode: Code[20]; StartOffset: Integer; EndOffset: Integer; UnitPrice: Decimal)
    var
        Price: Record "LT SQ2 Price";
    begin
        Price.Tag := Tag;
        Price."Item No." := ItemNo;
        Price."Sales Type" := SalesType;
        Price."Sales Code" := SalesCode;
        Price."Starting Date" := WorkDate() + StartOffset;
        if EndOffset <> 0 then
            Price."Ending Date" := WorkDate() + EndOffset;
        Price."Unit Price" := UnitPrice;
        Price.Insert();
    end;
}
