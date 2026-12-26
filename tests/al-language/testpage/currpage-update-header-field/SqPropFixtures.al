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
