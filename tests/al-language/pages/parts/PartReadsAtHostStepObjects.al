// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Objects of the PartReadsAtHostStep*.al files: the header and line tables, the trigger log, the row helper and the
// four part pages (A: logging triggers, C: the same without OnAfterGetCurrRecord, Q: quiet triggers, N: none).
// local object: the part pages and their triggers are under test.
// BC versions: 28.5 local; other versions by the corpus CI.

table 70200 "LT PRX Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 70201 "LT PRX Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Header Code"; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[50]) { }
    }
    keys { key(PK; "Header Code", "Line No.") { Clustered = true; } }
}

codeunit 70207 "LT PRX Rows"
{
    // Hosts is a list like 'H1:2,H2:1': header code and number of lines.
    procedure Seed(Hosts: Text)
    var
        Hdr: Record "LT PRX Header";
        Line: Record "LT PRX Line";
        HostText: Text;
        LineCount: Integer;
        i: Integer;
    begin
        Hdr.DeleteAll();
        Line.DeleteAll();
        foreach HostText in Hosts.Split(',') do begin
            Hdr."Code" := CopyStr(HostText, 1, 2);
            Hdr.Name := 'nm';
            Hdr.Insert();
            Evaluate(LineCount, CopyStr(HostText, 4));
            for i := 1 to LineCount do
                AddLine(Hdr."Code", i * 10000, 'row' + Format(i));
        end;
    end;

    procedure AddLine(HeaderCode: Code[20]; LineNo: Integer; Descr: Text[50])
    var
        Line: Record "LT PRX Line";
    begin
        Line."Header Code" := HeaderCode;
        Line."Line No." := LineNo;
        Line.Descr := Descr;
        Line.Insert();
    end;

    procedure ModifyLine(RowNo: Integer)
    var
        Line: Record "LT PRX Line";
    begin
        Line.Get('H1', 10000 * RowNo);
        Line.Descr := 'new' + Format(RowNo);
        Line.Modify();
    end;

    procedure DeleteLine(RowNo: Integer)
    var
        Line: Record "LT PRX Line";
    begin
        Line.Get('H1', 10000 * RowNo);
        Line.Delete();
    end;

    procedure Stored() Result: Text
    var
        Hdr: Record "LT PRX Header";
        Line: Record "LT PRX Line";
    begin
        if Hdr.FindSet() then
            repeat
                Result += '[' + Hdr."Code" + ',' + Hdr.Name + ']';
            until Hdr.Next() = 0;
        Result += '/' + Format(Line.Count());
    end;
}

codeunit 70203 "LT PRX Log A"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Steps: Text;

    procedure Add(Tag: Text; Hdr: Text; No: Integer; XHdr: Text; XNo: Integer)
    begin
        Buffer += Tag + '(' + Hdr + '.' + Format(No) + '<' + XHdr + '.' + Format(XNo) + ') ';
    end;

    procedure Plain(T: Text)
    begin
        Buffer += T + ' ';
    end;

    procedure Note(Name: Text)
    begin
        Steps += '|' + Name + ':' + DelChr(Buffer, '>', ' ');
        Buffer := '';
    end;

    procedure All(): Text
    begin
        exit(Steps);
    end;

    procedure Reset()
    begin
        Steps := '';
        Buffer := '';
    end;
}


codeunit 70204 "LT PRX Log C"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Steps: Text;

    procedure Add(Tag: Text; Hdr: Text; No: Integer; XHdr: Text; XNo: Integer)
    begin
        Buffer += Tag + '(' + Hdr + '.' + Format(No) + '<' + XHdr + '.' + Format(XNo) + ') ';
    end;

    procedure Plain(T: Text)
    begin
        Buffer += T + ' ';
    end;

    procedure Note(Name: Text)
    begin
        Steps += '|' + Name + ':' + DelChr(Buffer, '>', ' ');
        Buffer := '';
    end;

    procedure All(): Text
    begin
        exit(Steps);
    end;

    procedure Reset()
    begin
        Steps := '';
        Buffer := '';
    end;
}


codeunit 70205 "LT PRX Log Q"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Steps: Text;

    procedure Add(Tag: Text; Hdr: Text; No: Integer; XHdr: Text; XNo: Integer)
    begin
        Buffer += Tag + '(' + Hdr + '.' + Format(No) + '<' + XHdr + '.' + Format(XNo) + ') ';
    end;

    procedure Plain(T: Text)
    begin
        Buffer += T + ' ';
    end;

    procedure Note(Name: Text)
    begin
        Steps += '|' + Name + ':' + DelChr(Buffer, '>', ' ');
        Buffer := '';
    end;

    procedure All(): Text
    begin
        exit(Steps);
    end;

    procedure Reset()
    begin
        Steps := '';
        Buffer := '';
    end;
}


codeunit 70206 "LT PRX Log N"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Steps: Text;

    procedure Add(Tag: Text; Hdr: Text; No: Integer; XHdr: Text; XNo: Integer)
    begin
        Buffer += Tag + '(' + Hdr + '.' + Format(No) + '<' + XHdr + '.' + Format(XNo) + ') ';
    end;

    procedure Plain(T: Text)
    begin
        Buffer += T + ' ';
    end;

    procedure Note(Name: Text)
    begin
        Steps += '|' + Name + ':' + DelChr(Buffer, '>', ' ');
        Buffer := '';
    end;

    procedure All(): Text
    begin
        exit(Steps);
    end;

    procedure Reset()
    begin
        Steps := '';
        Buffer := '';
    end;
}


// Its triggers write the log: OnNewRecord, OnAfterGetRecord, OnAfterGetCurrRecord.
page 70200 "LT PRX Part A"
{
    PageType = ListPart;
    SourceTable = "LT PRX Line";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
                field(HC; Rec."Header Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N', Rec."Header Code", Rec."Line No." div 10000, xRec."Header Code", xRec."Line No." div 10000);
        Log.Plain('n');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('g', Rec."Header Code", Rec."Line No." div 10000, xRec."Header Code", xRec."Line No." div 10000);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c', Rec."Header Code", Rec."Line No." div 10000, xRec."Header Code", xRec."Line No." div 10000);
    end;

    var
        Log: Codeunit "LT PRX Log A";
}

// Its triggers write the log: OnNewRecord and OnAfterGetRecord, no OnAfterGetCurrRecord.
page 70201 "LT PRX Part C"
{
    PageType = ListPart;
    SourceTable = "LT PRX Line";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
                field(HC; Rec."Header Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N', Rec."Header Code", Rec."Line No." div 10000, xRec."Header Code", xRec."Line No." div 10000);
        Log.Plain('n');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('g', Rec."Header Code", Rec."Line No." div 10000, xRec."Header Code", xRec."Line No." div 10000);
    end;

    var
        Log: Codeunit "LT PRX Log C";
}

// It has triggers that leave no trace.
page 70202 "LT PRX Part Q"
{
    PageType = ListPart;
    SourceTable = "LT PRX Line";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
                field(HC; Rec."Header Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        N: Integer;
    begin
        N := Rec."Line No.";
    end;

    trigger OnAfterGetCurrRecord()
    var
        N: Integer;
    begin
        N := Rec."Line No.";
    end;
}

// It has no trigger.
page 70203 "LT PRX Part N"
{
    PageType = ListPart;
    SourceTable = "LT PRX Line";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
                field(HC; Rec."Header Code") { ApplicationArea = All; }
            }
        }
    }
}
