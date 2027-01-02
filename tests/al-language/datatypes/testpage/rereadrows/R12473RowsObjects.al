table 87470 "RVQ R Head"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Description; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 87471 "RVQ R Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Description; Text[30]) { }
    }
    keys { key(PK; "Head No.", "Line No.") { Clustered = true; } }
}

table 87472 "RVQ R Empty"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 87473 "RVQ R Mod"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Description; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 87470 "RVQ R Log"
{
    SingleInstance = true;

    var
        Trace: Text;

    procedure Add(Value: Text)
    begin
        Trace += Value + ' ';
    end;

    procedure Clear()
    begin
        Trace := '';
    end;

    procedure Get(): Text
    begin
        exit(Trace.TrimEnd());
    end;
}

page 87470 "RVQ R Lines"
{
    PageType = ListPart;
    SourceTable = "RVQ R Line";

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Txt; Rec.Description) { ApplicationArea = All; } }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('lR:' + Rec.Description);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('lC:' + Rec.Description);
    end;
}

page 87471 "RVQ R Fact"
{
    PageType = CardPart;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field(FNo; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('cR:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('cC:' + Rec."No.");
    end;
}

page 87472 "RVQ R List"
{
    PageType = List;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
            part(Lines; "RVQ R Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Fact; "RVQ R Fact")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('hR:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('hC:' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('Q:' + Format(CloseAction));
        exit(true);
    end;
}

page 87491 "RVQ R Fact Lines List"
{
    PageType = List;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
        area(FactBoxes)
        {
            part(Lines; "RVQ R Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('hC:' + Rec."No.");
    end;
}

page 87492 "RVQ R Body Card List"
{
    PageType = List;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(Fact; "RVQ R Fact")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('hC:' + Rec."No.");
    end;
}

page 87473 "RVQ R Plain List"
{
    PageType = List;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }
}

page 87474 "RVQ R Card Fill"
{
    PageType = Card;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    var
        Buffer: Record "RVQ R Head";

    trigger OnOpenPage()
    begin
        Buffer.Get('A');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('F' + Which);
        Rec := Buffer;
        exit(true);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('Q:' + Format(CloseAction));
        exit(true);
    end;
}

page 87475 "RVQ R Card True"
{
    PageType = Card;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('F' + Which);
        if Rec.Find(Which) then;
        exit(true);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('Q:' + Format(CloseAction));
        exit(true);
    end;
}

page 87476 "RVQ R Card None"
{
    PageType = Card;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('Q:' + Format(CloseAction));
        exit(true);
    end;
}

page 87477 "RVQ R E List"
{
    PageType = List;
    SourceTable = "RVQ R Empty";

    layout
    {
        area(Content)
        {
            repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('list');
    end;
}

page 87478 "RVQ R E Card"
{
    PageType = Card;
    SourceTable = "RVQ R Empty";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('card');
    end;
}

page 87479 "RVQ R E Sheet"
{
    PageType = Worksheet;
    SourceTable = "RVQ R Empty";

    layout
    {
        area(Content)
        {
            repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('sheet');
    end;
}

page 87480 "RVQ R E ListPart"
{
    PageType = ListPart;
    SourceTable = "RVQ R Empty";

    layout
    {
        area(Content)
        {
            repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('listpart');
    end;
}

page 87481 "RVQ R E CardPart"
{
    PageType = CardPart;
    SourceTable = "RVQ R Empty";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('cardpart');
    end;
}

page 87482 "RVQ R Host List"
{
    PageType = Card;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Sub; "RVQ R E List") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('host');
    end;
}

page 87487 "RVQ R Host Card"
{
    PageType = Card;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Sub; "RVQ R E Card") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('host');
    end;
}

page 87488 "RVQ R Host Sheet"
{
    PageType = Card;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Sub; "RVQ R E Sheet") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('host');
    end;
}

page 87489 "RVQ R Host ListPart"
{
    PageType = Card;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Sub; "RVQ R E ListPart") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('host');
    end;
}

page 87490 "RVQ R Host CardPart"
{
    PageType = Card;
    SourceTable = "RVQ R Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Sub; "RVQ R E CardPart") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "RVQ R Log";
    begin
        Log.Add('host');
    end;
}

page 87483 "RVQ R Mod Card"
{
    PageType = Card;
    SourceTable = "RVQ R Mod";

    layout
    {
        area(Content)
        {
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

page 87484 "RVQ R Mod List"
{
    PageType = List;
    SourceTable = "RVQ R Mod";

    layout
    {
        area(Content)
        {
            repeater(Rows) { field(Description; Rec.Description) { ApplicationArea = All; } }
        }
    }
}

page 87485 "RVQ R Mod Plain"
{
    PageType = Card;
    SourceTable = "RVQ R Mod";

    layout
    {
        area(Content)
        {
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

page 87486 "RVQ R Act"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "RVQ R Mod";
                    Log: Codeunit "RVQ R Log";
                begin
                    Row.Get('A');
                    Log.Add('act(' + Row.Description + ')');
                end;
            }
        }
    }
}

codeunit 87472 "RVQ R Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"RVQ R Mod Card", 'OnModifyRecordEvent', '', false, false)]
    local procedure CardModify(var Rec: Record "RVQ R Mod"; var xRec: Record "RVQ R Mod"; var AllowModify: Boolean)
    begin
        Seen(Rec.Description, xRec.Description);
    end;

    [EventSubscriber(ObjectType::Page, Page::"RVQ R Mod List", 'OnModifyRecordEvent', '', false, false)]
    local procedure ListModify(var Rec: Record "RVQ R Mod"; var xRec: Record "RVQ R Mod"; var AllowModify: Boolean)
    begin
        Seen(Rec.Description, xRec.Description);
    end;

    local procedure Seen(NewValue: Text; OldValue: Text)
    var
        Row: Record "RVQ R Mod";
        Log: Codeunit "RVQ R Log";
    begin
        Row.Get('A');
        Log.Add('sub(' + NewValue + ',x=' + OldValue + ',st=' + Row.Description + ')');
    end;
}
