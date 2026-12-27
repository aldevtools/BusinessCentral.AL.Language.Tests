// Fixtures of HostNewSeveralParts.Codeunit.al: the host, line and side tables and the part pages, each logging its triggers in "SH Trace".
// local object: the part's SourceTableView, page type and triggers are under test.
// BC versions: 27.5, 28.5, 29.0

table 99230 "HNV Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Cust; Code[20]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Host: Record "HNV Host";
        Log: Codeunit "SH Trace";
    begin
        if "No." = '' then
            "No." := 'A' + Format(Host.Count() + 1);
        Log.Add('I:' + "No.");
    end;
}

table 99231 "HNV Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Host No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Kind; Option) { OptionMembers = A,B; }
        field(4; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Host No.", "Line No.") { Clustered = true; }
        key(K2; Descr) { }
    }
}

table 99232 "HNV Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Host No."; Code[20]) { }
        field(2; "Entry No."; Integer) { }
        field(3; Grp; Option) { OptionMembers = A,B; }
    }

    keys
    {
        key(PK; "Host No.", "Entry No.") { Clustered = true; }
    }
}

page 99200 "HNV Lines"
{
    PageType = ListPart;
    SourceTable = "HNV Line";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        Log.Add('aO');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('aN:' + Rec."Host No." + '/' + Format(Rec.Kind));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('aR:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('aC:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;
}

page 99201 "HNV Lines Const"
{
    PageType = ListPart;
    SourceTable = "HNV Line";
    SourceTableView = where(Kind = const(B));
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        Log.Add('aO');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('aN:' + Rec."Host No." + '/' + Format(Rec.Kind));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('aR:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('aC:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;
}

page 99202 "HNV Lines Sort"
{
    PageType = ListPart;
    SourceTable = "HNV Line";
    SourceTableView = sorting(Descr);
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        Log.Add('aO');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('aN:' + Rec."Host No." + '/' + Format(Rec.Kind));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('aR:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('aC:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;
}

page 99203 "HNV Lines Both"
{
    PageType = ListPart;
    SourceTable = "HNV Line";
    SourceTableView = sorting(Descr) where(Kind = const(B));
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        Log.Add('aO');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('aN:' + Rec."Host No." + '/' + Format(Rec.Kind));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('aR:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('aC:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;
}

page 99204 "HNV Lines Full"
{
    PageType = ListPart;
    SourceTable = "HNV Line";
    SourceTableView = where(Kind = const(B));
    AutoSplitKey = true;
    DelayedInsert = true;
    MultipleNewLines = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        Log.Add('aO');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('aF:' + Which + '=' + Format(Found, 0, 9));
        exit(Found);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('aN:' + Rec."Host No." + '/' + Format(Rec.Kind));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('aR:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('aC:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;
}

page 99205 "HNV Side List"
{
    PageType = ListPart;
    SourceTable = "HNV Side";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(EntryCtl; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('sN:' + Rec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('sR:' + Rec."Host No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('sC:' + Rec."Host No.");
    end;
}

page 99206 "HNV Side Card"
{
    PageType = CardPart;
    SourceTable = "HNV Side";

    layout
    {
        area(Content)
        {
            field(EntryCtl; Rec."Entry No.") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('cN:' + Rec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('cR:' + Rec."Host No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('cC:' + Rec."Host No.");
    end;
}

page 99207 "HNV Prov Card"
{
    PageType = CardPart;
    SourceTable = "HNV Side";

    layout
    {
        area(Content)
        {
            field(EntryCtl; Rec."Entry No.") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('vN:' + Rec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('vR:' + Rec."Host No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('vC:' + Rec."Host No.");
    end;
}

page 99208 "HNV Hidden Card"
{
    PageType = CardPart;
    SourceTable = "HNV Side";

    layout
    {
        area(Content)
        {
            field(EntryCtl; Rec."Entry No.") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('hR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;
}
