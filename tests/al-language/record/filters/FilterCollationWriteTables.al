// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope. Tables and log codeunit of "Write Collation Pairs" (FilterCollationWrites.al): single and two-field Text and Code
//   primary keys whose OnModify and OnDelete write xRec and Rec into a log.
// BC versions: 27, 28, 29

// local object: its own keys and triggers are what the test measures
table 99802 "FC WriteText"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "FC WriteLog";
    begin
        Log.Add('M ' + xRec.K + '>' + Rec.K + ' ' + Format(xRec.F) + '>' + Format(Rec.F));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "FC WriteLog";
    begin
        Log.Add('D ' + xRec.K + '>' + Rec.K + ' ' + Format(xRec.F) + '>' + Format(Rec.F));
    end;
}

// local object: its own keys and triggers are what the test measures
table 99803 "FC WriteCode"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; F; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "FC WriteLog";
    begin
        Log.Add('M ' + xRec.K + '>' + Rec.K + ' ' + Format(xRec.F) + '>' + Format(Rec.F));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "FC WriteLog";
    begin
        Log.Add('D ' + xRec.K + '>' + Rec.K + ' ' + Format(xRec.F) + '>' + Format(Rec.F));
    end;
}

// local object: its own keys and triggers are what the test measures
table 99804 "FC WriteTwo Text"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; K; Text[20]) { }
        field(3; F; Integer) { }
    }
    keys
    {
        key(PK; A, K) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "FC WriteLog";
    begin
        Log.Add('M ' + xRec.K + '>' + Rec.K + ' ' + Format(xRec.F) + '>' + Format(Rec.F));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "FC WriteLog";
    begin
        Log.Add('D ' + xRec.K + '>' + Rec.K + ' ' + Format(xRec.F) + '>' + Format(Rec.F));
    end;
}

// local object: its own keys and triggers are what the test measures
table 99805 "FC WriteTwo Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; A; Integer) { }
        field(2; K; Code[20]) { }
        field(3; F; Integer) { }
    }
    keys
    {
        key(PK; A, K) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "FC WriteLog";
    begin
        Log.Add('M ' + xRec.K + '>' + Rec.K + ' ' + Format(xRec.F) + '>' + Format(Rec.F));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "FC WriteLog";
    begin
        Log.Add('D ' + xRec.K + '>' + Rec.K + ' ' + Format(xRec.F) + '>' + Format(Rec.F));
    end;
}

codeunit 99802 "FC WriteLog"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Reset()
    begin
        Lines := '';
    end;

    procedure Add(Line: Text)
    begin
        Lines += ' [' + Line + ']';
    end;

    procedure Get(): Text
    begin
        exit(Lines);
    end;
}
