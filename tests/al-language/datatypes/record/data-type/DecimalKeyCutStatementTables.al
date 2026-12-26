// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects tables 52400-52418, table extensions 52367-52372
// Probe: AL Runner pull request 10988. The tables of the statement cells: every trigger place of a modify and of a delete, one table per place and shape.
// local object: a table trigger, a table extension trigger, a subscriber and a database trigger each need their own table; P has the Decimal
// field as its whole primary key, S holds it in a unique key, a plain key and no key.
// Values: Hit = 0.00000000001234567891 (20 decimals), Long = 0.0000000000123456789199999999 (28 decimals, cut to 20 it is Hit), Lo and Hi
//   one unit of the 20th decimal below and above Hit. Rows: Id 1 = Lo (Amt 1), Id 2 = Hit (Amt 10), Id 3 = Hi (Amt 100).
// BC versions: 27+

table 52400 "DKR P None"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Amt; Decimal) { }
        field(4; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 52401 "DKR P Table"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Amt; Decimal) { }
        field(4; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }

    trigger OnModify()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('M', Rec.Id);
    end;

    trigger OnDelete()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('D', Rec.Id);
    end;
}

table 52402 "DKR P ExtBefore"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Amt; Decimal) { }
        field(4; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 52403 "DKR P ExtOn"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Amt; Decimal) { }
        field(4; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 52404 "DKR P ExtAfter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Amt; Decimal) { }
        field(4; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 52405 "DKR P SubBefore"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Amt; Decimal) { }
        field(4; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 52406 "DKR P SubAfter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Amt; Decimal) { }
        field(4; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 52407 "DKR P Db"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Amt; Decimal) { }
        field(4; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 52408 "DKR S None"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Nk; Decimal) { }
        field(4; Loose; Decimal) { }
        field(5; Amt; Decimal) { }
        field(6; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueUq; Uq) { Unique = true; }
        key(PlainNk; Nk) { }
    }
}

table 52409 "DKR S Table"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Nk; Decimal) { }
        field(4; Loose; Decimal) { }
        field(5; Amt; Decimal) { }
        field(6; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueUq; Uq) { Unique = true; }
        key(PlainNk; Nk) { }
    }

    trigger OnModify()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('M', Rec.Id);
    end;

    trigger OnDelete()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('D', Rec.Id);
    end;
}

table 52410 "DKR S ExtBefore"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Nk; Decimal) { }
        field(4; Loose; Decimal) { }
        field(5; Amt; Decimal) { }
        field(6; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueUq; Uq) { Unique = true; }
        key(PlainNk; Nk) { }
    }
}

table 52411 "DKR S ExtOn"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Nk; Decimal) { }
        field(4; Loose; Decimal) { }
        field(5; Amt; Decimal) { }
        field(6; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueUq; Uq) { Unique = true; }
        key(PlainNk; Nk) { }
    }
}

table 52412 "DKR S ExtAfter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Nk; Decimal) { }
        field(4; Loose; Decimal) { }
        field(5; Amt; Decimal) { }
        field(6; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueUq; Uq) { Unique = true; }
        key(PlainNk; Nk) { }
    }
}

table 52413 "DKR S SubBefore"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Nk; Decimal) { }
        field(4; Loose; Decimal) { }
        field(5; Amt; Decimal) { }
        field(6; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueUq; Uq) { Unique = true; }
        key(PlainNk; Nk) { }
    }
}

table 52414 "DKR S SubAfter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Nk; Decimal) { }
        field(4; Loose; Decimal) { }
        field(5; Amt; Decimal) { }
        field(6; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueUq; Uq) { Unique = true; }
        key(PlainNk; Nk) { }
    }
}

table 52415 "DKR S Db"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uq; Decimal) { }
        field(3; Nk; Decimal) { }
        field(4; Loose; Decimal) { }
        field(5; Amt; Decimal) { }
        field(6; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueUq; Uq) { Unique = true; }
        key(PlainNk; Nk) { }
    }
}

tableextension 52367 "DKR P ExtBefore Ext" extends "DKR P ExtBefore"
{
    trigger OnBeforeModify()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('M', Rec.Id);
    end;

    trigger OnBeforeDelete()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('D', Rec.Id);
    end;
}

tableextension 52368 "DKR P ExtOn Ext" extends "DKR P ExtOn"
{
    trigger OnModify()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('M', Rec.Id);
    end;

    trigger OnDelete()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('D', Rec.Id);
    end;
}

tableextension 52369 "DKR P ExtAfter Ext" extends "DKR P ExtAfter"
{
    trigger OnAfterModify()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('M', Rec.Id);
    end;

    trigger OnAfterDelete()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('D', Rec.Id);
    end;
}

tableextension 52370 "DKR S ExtBefore Ext" extends "DKR S ExtBefore"
{
    trigger OnBeforeModify()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('M', Rec.Id);
    end;

    trigger OnBeforeDelete()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('D', Rec.Id);
    end;
}

tableextension 52371 "DKR S ExtOn Ext" extends "DKR S ExtOn"
{
    trigger OnModify()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('M', Rec.Id);
    end;

    trigger OnDelete()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('D', Rec.Id);
    end;
}

tableextension 52372 "DKR S ExtAfter Ext" extends "DKR S ExtAfter"
{
    trigger OnAfterModify()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('M', Rec.Id);
    end;

    trigger OnAfterDelete()
    var
        Fix: Codeunit "DKR Fixture";
    begin
        Fix.Log('D', Rec.Id);
    end;
}

table 52416 "DKR Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; What; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}
