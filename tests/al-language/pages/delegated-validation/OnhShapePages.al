// local object: each page differs from "ONH Doc" in one fact of the page, its part, its table or the code around it.
page 78445 "ONH Doc"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78446 "ONH Doc Part"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78447 "ONH Doc InsFalse"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(false);
    end;

    var
        InputText: Text[20];
}

page 78448 "ONH Doc InsFalse Part"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(false);
    end;

    var
        InputText: Text[20];
}

page 78449 "ONH Doc NewRec"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Description := 'NEW';
    end;

    var
        InputText: Text[20];
}

page 78450 "ONH Doc NewRec Part"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Description := 'NEW';
    end;

    var
        InputText: Text[20];
}

page 78451 "ONH Doc PageExt"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

pageextension 78441 "ONH Doc PageExt Ext" extends "ONH Doc PageExt"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(true);
    end;
}

page 78452 "ONH Doc PageExt Part"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

pageextension 78442 "ONH Doc PageExt Part Ext" extends "ONH Doc PageExt Part"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(true);
    end;
}

page 78453 "ONH Doc PageSub"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78454 "ONH Doc PageSub Part"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78455 "ONH Doc TabSub"
{
    PageType = Document;
    SourceTable = "ONH Row Sub";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78456 "ONH Doc TabSub Part"
{
    PageType = Document;
    SourceTable = "ONH Row Sub";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78457 "ONH Doc TabExt"
{
    PageType = Document;
    SourceTable = "ONH Row Ext";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78458 "ONH Doc TabExt Part"
{
    PageType = Document;
    SourceTable = "ONH Row Ext";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78459 "ONH Doc OnModify"
{
    PageType = Document;
    SourceTable = "ONH Row Modify";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78460 "ONH Doc OnModify Part"
{
    PageType = Document;
    SourceTable = "ONH Row Modify";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78461 "ONH Doc LineTrigger"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines Trigger") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78462 "ONH Doc LineExt"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines Ext") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78463 "ONH Doc LineSub"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines Sub") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78464 "ONH Doc FactBox"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78465 "ONH Doc LineSorted"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines Sorted") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78466 "ONH Doc Kind Part"
{
    PageType = Document;
    SourceTable = "ONH Row Kind";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78467 "ONH Doc Kind"
{
    PageType = Document;
    SourceTable = "ONH Row Kind";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78468 "ONH Doc TwoFields"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Descr; Rec.Description) { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78469 "ONH Doc Harmless"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Seen := InputText; end; }
            }
        }
    }
    var
        InputText: Text[20];
        Seen: Text;
}

page 78470 "ONH Doc Harmless First"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Seen := InputText; end; }
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    var
        InputText: Text[20];
        Seen: Text;
}

page 78471 "ONH Doc Plain First"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Scan; InputText) { ApplicationArea = All; }
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78472 "ONH Doc Plain Triggers"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; }
            }
        }
    }
    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        InputText: Text[20];
}

page 78473 "ONH Doc Plain FieldVal"
{
    PageType = Document;
    SourceTable = "ONH Row FieldVal";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78474 "ONH Doc Plain"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78475 "ONH Doc Plain Part"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; }
            }
            part(Lines; "ONH Lines") { ApplicationArea = All; SubPageLink = "Code Field" = field("No."); }
        }
    }
    var
        InputText: Text[20];
}

page 78476 "ONH Doc NoInsert"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78477 "ONH Doc Delayed"
{
    PageType = Document;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}

page 78478 "ONH Card Modify"
{
    PageType = Card;
    SourceTable = "ONH Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Scan; InputText) { ApplicationArea = All; trigger OnValidate() begin Rec.Description := InputText; Rec.Modify(); end; }
            }
        }
    }
    var
        InputText: Text[20];
}
