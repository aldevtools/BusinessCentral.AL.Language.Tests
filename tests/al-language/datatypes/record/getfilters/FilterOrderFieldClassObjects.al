// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getfilters-method
// Scope: in-scope
// Fixtures of FilterOrderFieldClassTests.al (al-runner issue 9510): tables with stored fields, FlowFields and FlowFilters in several number orders.
// local object: the field classes, the field numbers and the place of each field in the declaration are what is under test.

table 87198 "GFO Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Row Id"; Integer) { }
        field(3; Day; Integer) { }
        field(4; Amount; Decimal) { }
        field(5; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 87199 "GFO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Code[10]) { }
        field(3; "Early Filter"; Integer) { FieldClass = FlowFilter; }
        field(4; "Line Name"; Text[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("GFO Line".Name where("Row Id" = field(Id), Day = field("Day Filter")));
        }
        field(5; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("GFO Line".Amount where("Row Id" = field(Id), Day = field("Day Filter")));
        }
        field(6; "Day Filter"; Integer) { FieldClass = FlowFilter; }
        field(7; "Has Lines"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("GFO Line" where("Row Id" = field(Id), Day = field("Early Filter")));
        }
        field(8; "Spare Filter"; Integer) { FieldClass = FlowFilter; }
        field(9; "Late Code"; Code[10]) { }
        field(10; "Cap Sum"; Decimal)
        {
            Caption = 'A Sum';
            FieldClass = FlowField;
            CalcFormula = sum("GFO Line".Amount where("Row Id" = field(Id), Day = field("Cap Filter")));
        }
        field(11; "Cap Filter"; Integer)
        {
            Caption = 'Z Day';
            FieldClass = FlowFilter;
        }
        field(12; "No. of Lines"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("GFO Line" where("Row Id" = field(Id)));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 87198 "GFO Row Ext" extends "GFO Row"
{
    fields
    {
        field(87199; "Ext Total"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("GFO Line".Amount where("Row Id" = field(Id), Day = field("Ext Filter")));
        }
        field(87198; "Ext Filter"; Integer) { FieldClass = FlowFilter; }
        field(87200; "Ext Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(87197; "Ext Code 2"; Code[10]) { DataClassification = SystemMetadata; }
    }
}

// The fields stand out of number order on purpose.
table 87200 "GFO Swapped"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(9; "High Code"; Code[10]) { }
        field(8; "Swap Total"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("GFO Line".Amount where("Row Id" = field(Id), Day = field("Swap Filter")));
        }
        field(10; "High Filter"; Integer) { FieldClass = FlowFilter; }
        field(2; "Low Code"; Code[10]) { }
        field(3; "Swap Filter"; Integer) { FieldClass = FlowFilter; }
        field(4; "Low Total"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("GFO Line".Amount where("Row Id" = field(Id), Day = field("High Filter")));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: the page and the tests share this log; the test that uses it empties it first.
codeunit 87199 "GFO Log"
{
    SingleInstance = true;

    var
        Entry: Text;

    procedure Put(NewEntry: Text)
    begin
        Entry := NewEntry;
    end;

    procedure Take() Result: Text
    begin
        Result := Entry;
        Entry := '';
    end;
}

page 87199 "GFO Rows"
{
    PageType = List;
    SourceTable = "GFO Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "GFO Log";
    begin
        Log.Put(Rec.GetFilters() + ' / ' + Rec.GetView());
    end;
}
