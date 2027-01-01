// Fixtures for LookupCloseOnlyCalleeTests.al (al-runner issue 10499): the host tables and List pages for the cells whose handler's called code sets a
// value on the host test page. Every table trigger, field trigger, control trigger and page trigger here writes a short entry to "LKV Log":
// tIns tMod tRen tDel (table), pIns pMod (page), v<field> (field OnValidate), cCtl (control OnValidate). The lookup page and the related table are
// those of LookupCloseOnlyShapeObjects.al.

codeunit 51546 "LKV Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Handled: Integer;

    procedure Clear()
    begin
        Entries := '';
        Handled := 0;
    end;

    procedure Handler()
    begin
        Handled += 1;
    end;

    procedure HandlerCount(): Integer
    begin
        exit(Handled);
    end;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ',';
        Entries += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

table 51543 "LKV Host"
{
    fields
    {
        field(1; "No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vNo');
            end;
        }
        field(2; SetsRef; Text[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vSR');
                Ref := 'C2';
            end;
        }
        field(3; SetsKey; Text[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vSK');
                "No." := 'Z1';
            end;
        }
        field(4; SetsOther; Text[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vSO');
                Other := 'x';
            end;
        }
        field(5; Other; Text[10]) { }
        field(6; CtlValue; Text[10]) { }
        field(7; SetsRefFail; Text[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vSF');
                Ref := 'C2';
                Error('stop');
            end;
        }
        field(10; Ref; Code[20])
        {
            TableRelation = "LKS Rel"."No.";
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vRef');
            end;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tIns');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tMod');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tRen');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tDel');
    end;
}

page 51543 "LKV Host List"
{
    PageType = List;
    SourceTable = "LKV Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref) { }
                field(SetsRef; Rec.SetsRef) { }
                field(SetsKey; Rec.SetsKey) { }
                field(SetsOther; Rec.SetsOther) { }
                field(Other; Rec.Other) { }
                field(SetsRefFail; Rec.SetsRefFail) { }
                field(CtlValue; Rec.CtlValue)
                {
                    trigger OnValidate()
                    var
                        Log: Codeunit "LKV Log";
                    begin
                        Log.Add('cCtl');
                        Rec.Ref := 'C2';
                    end;
                }
                field(RefAgain; Rec.Ref) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('pIns');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('pMod');
        exit(true);
    end;
}

table 51544 "LKV HostIns"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Plain; Text[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vP');
            end;
        }
        field(10; Ref; Code[20]) { TableRelation = "LKS Rel"."No."; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tIns');
        Ref := 'C2';
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tMod');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tRen');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tDel');
    end;
}

page 51544 "LKV HostIns List"
{
    PageType = List;
    SourceTable = "LKV HostIns";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref) { }
                field(Plain; Rec.Plain) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('pIns');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('pMod');
        exit(true);
    end;
}

table 51549 "LKV HostKey"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Plain; Text[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vP');
            end;
        }
        field(10; Ref; Code[20]) { TableRelation = "LKS Rel"."No."; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tIns');
        "No." := 'Z1';
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tMod');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tRen');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tDel');
    end;
}

page 51549 "LKV HostKey List"
{
    PageType = List;
    SourceTable = "LKV HostKey";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Ref; Rec.Ref) { }
                field(Plain; Rec.Plain) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('pIns');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('pMod');
        exit(true);
    end;
}

table 51545 "LKV Host2"
{
    fields
    {
        field(1; K1; Code[10]) { }
        field(2; K2; Code[10]) { }
        field(3; Plain; Text[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LKV Log";
            begin
                Log.Add('vP');
            end;
        }
        field(10; Ref; Code[20]) { TableRelation = "LKS Rel"."No."; }
    }
    keys
    {
        key(PK; K1, K2) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tIns');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tMod');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tRen');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('tDel');
    end;
}

page 51545 "LKV Host2 List"
{
    PageType = List;
    SourceTable = "LKV Host2";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(K1; Rec.K1) { }
                field(K2; Rec.K2) { }
                field(Ref; Rec.Ref) { }
                field(Plain; Rec.Plain) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('pIns');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LKV Log";
    begin
        Log.Add('pMod');
        exit(true);
    end;
}

// The publisher the handler calls. Its own, because codeunit "LKS Work" holds the log of the LKS tests.
codeunit 51548 "LKV Work"
{
    procedure Raise()
    begin
        OnWork();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnWork()
    begin
    end;
}
