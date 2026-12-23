// Fixtures for LookupCloseOnlyShapeTests.al (al-runner issue 10499): the related tables and their lookup pages, one host table and List page for each
// question (typed non-key fields; a table field property on the looked-up field; an InitValue; what the relation names), and the objects a
// handler's called procedure uses. Numeric, NotBlank and the other properties sit on the table field only; no control sets one.

codeunit 51447 "LKS Log"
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
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

table 51448 "LKS Rel"
{
    LookupPageId = "LKS Look";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(3; Alt; Code[20]) { }
        field(4; Sec; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(SK; Sec) { }
    }
}

table 51449 "LKS Tmp"
{
    TableType = Temporary;
    LookupPageId = "LKS Tmp Look";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 51448 "LKS Look"
{
    PageType = List;
    SourceTable = "LKS Rel";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 51449 "LKS Tmp Look"
{
    PageType = List;
    SourceTable = "LKS Tmp";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

table 51450 "LKS Host"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Note; Text[50]) { }
        field(3; Note2; Text[50]) { }
        field(4; Amount; Integer) { }
        field(5; Flag; Boolean) { }
        field(10; Ref; Code[20]) { TableRelation = "LKS Rel"."No."; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 51450 "LKS Host List"
{
    PageType = List;
    SourceTable = "LKS Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Note; Rec.Note) { }
                field(Note2; Rec.Note2) { }
                field(Amount; Rec.Amount) { }
                field(Flag; Rec.Flag) { }
                field(Ref; Rec.Ref) { }
            }
        }
    }
}

table 51451 "LKS HostP"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Note; Text[50]) { }
        field(10; NotEditable; Code[20])
        {
            TableRelation = "LKS Rel"."No.";
            Editable = false;
        }
        field(11; NotEnabled; Code[20])
        {
            TableRelation = "LKS Rel"."No.";
            Enabled = false;
        }
        field(12; NotBlankRef; Code[20])
        {
            TableRelation = "LKS Rel"."No.";
            NotBlank = true;
        }
        field(13; NoValidate; Code[20])
        {
            TableRelation = "LKS Rel"."No.";
            ValidateTableRelation = false;
        }
        field(14; NoTest; Code[20])
        {
            TableRelation = "LKS Rel"."No.";
            TestTableRelation = false;
            ValidateTableRelation = false;
        }
        field(15; NumericRef; Code[20])
        {
            TableRelation = "LKS Rel"."No.";
            Numeric = true;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 51451 "LKS HostP List"
{
    PageType = List;
    SourceTable = "LKS HostP";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Note; Rec.Note) { }
                field(NotEditable; Rec.NotEditable) { }
                field(NotEnabled; Rec.NotEnabled) { }
                field(NotBlankRef; Rec.NotBlankRef) { }
                field(NoValidate; Rec.NoValidate) { }
                field(NoTest; Rec.NoTest) { }
                field(NumericRef; Rec.NumericRef) { }
            }
        }
    }
}

table 51452 "LKS HostI"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Note; Text[50]) { }
        field(10; InitRef; Code[20])
        {
            TableRelation = "LKS Rel"."No.";
            InitValue = 'C1';
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 51452 "LKS HostI List"
{
    PageType = List;
    SourceTable = "LKS HostI";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Note; Rec.Note) { }
                field(InitRef; Rec.InitRef) { }
            }
        }
    }
}

table 51453 "LKS HostR"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Note; Text[50]) { }
        field(10; NonKey; Code[20]) { TableRelation = "LKS Rel".Alt; }
        field(11; SecKey; Code[20]) { TableRelation = "LKS Rel".Sec; }
        field(12; TempRef; Code[20]) { TableRelation = "LKS Tmp"."No."; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 51453 "LKS HostR List"
{
    PageType = List;
    SourceTable = "LKS HostR";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Note; Rec.Note) { }
                field(NonKey; Rec.NonKey) { }
                field(SecKey; Rec.SecKey) { }
                field(TempRef; Rec.TempRef) { }
            }
        }
    }
}

page 51454 "LKS Side"
{
    PageType = List;
    SourceTable = "LKS Rel";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "LKS Log";

    trigger OnOpenPage()
    begin
        Log.Add('side open ' + Rec."No.");
    end;

    trigger OnClosePage()
    begin
        Log.Add('side close');
    end;
}

codeunit 51455 "LKS Work"
{
    var
        TempRel: Record "LKS Rel" temporary;
        Log: Codeunit "LKS Log";

    procedure ResetTemp()
    begin
        TempRel.Reset();
        TempRel.DeleteAll();
    end;

    procedure ReadRow()
    var
        Rel: Record "LKS Rel";
    begin
        if Rel.FindFirst() then
            Log.Add('read ' + Rel."No.")
        else
            Log.Add('read none');
    end;

    procedure WriteTemp()
    begin
        TempRel.Init();
        TempRel."No." := 'T' + Format(TempRel.Count() + 1);
        TempRel.Insert();
        Log.Add('temp ' + Format(TempRel.Count()));
    end;

    procedure RunSidePage()
    var
        Side: TestPage "LKS Side";
    begin
        Side.Trap();
        Page.Run(Page::"LKS Side");
        Log.Add('side shows ' + Side."No.".Value());
        Side.Close();
    end;

    procedure Raise(Kind: Integer)
    begin
        OnWork(Kind);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnWork(Kind: Integer)
    begin
    end;
}
