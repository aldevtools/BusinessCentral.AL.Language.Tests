// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: ALT Universal (60000), SH Trace (53001); NoSourcePartTypedCallPages.al (page "LT NSC Part")
//
// The pages of NoSourcePartTypedCallCounts.al (codeunit 78211): Card, ListPlus and Document hosts with 2 or 7 fields, or with
// 2 or 7 parts without a source table (all the same CardPart), whose OnModifyRecord logs.

// local object: the number of host fields is under test.
page 78211 "LT NSC Card Fields2"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
                field(Other; Rec."Description Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field" + '|' + Rec."Description Field");
    end;
}

// local object: the number of host fields is under test.
page 78212 "LT NSC ListPlus Fields2"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
                field(Other; Rec."Description Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field" + '|' + Rec."Description Field");
    end;
}

// local object: the number of host fields is under test.
page 78213 "LT NSC Document Fields2"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
                field(Other; Rec."Description Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field" + '|' + Rec."Description Field");
    end;
}

// local object: the number of host fields is under test.
page 78214 "LT NSC Card Fields7"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
                field(Flag; Rec."Boolean Field") { ApplicationArea = All; }
                field(Num; Rec."Integer Field") { ApplicationArea = All; }
                field(Amount; Rec."Decimal Field") { ApplicationArea = All; }
                field(Other; Rec."Description Field") { ApplicationArea = All; }
                field(CodeValue; Rec."Code Field") { ApplicationArea = All; }
                field(DateValue; Rec."Date Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field" + '|' + Rec."Description Field");
    end;
}

// local object: the number of host fields is under test.
page 78215 "LT NSC ListPlus Fields7"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
                field(Flag; Rec."Boolean Field") { ApplicationArea = All; }
                field(Num; Rec."Integer Field") { ApplicationArea = All; }
                field(Amount; Rec."Decimal Field") { ApplicationArea = All; }
                field(Other; Rec."Description Field") { ApplicationArea = All; }
                field(CodeValue; Rec."Code Field") { ApplicationArea = All; }
                field(DateValue; Rec."Date Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field" + '|' + Rec."Description Field");
    end;
}

// local object: the number of host fields is under test.
page 78216 "LT NSC Document Fields7"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
                field(Flag; Rec."Boolean Field") { ApplicationArea = All; }
                field(Num; Rec."Integer Field") { ApplicationArea = All; }
                field(Amount; Rec."Decimal Field") { ApplicationArea = All; }
                field(Other; Rec."Description Field") { ApplicationArea = All; }
                field(CodeValue; Rec."Code Field") { ApplicationArea = All; }
                field(DateValue; Rec."Date Field") { ApplicationArea = All; }
            }
            part(Sub; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field" + '|' + Rec."Description Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78217 "LT NSC Card Parts2"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78218 "LT NSC ListPlus Parts2"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78219 "LT NSC Document Parts2"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78220 "LT NSC Card Parts2 FactBox"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78221 "LT NSC ListPlus Parts2 FactBox"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78222 "LT NSC Document Parts2 FactBox"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78223 "LT NSC Card Parts7"
{
    PageType = Card;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
            part(Sub3; "LT NSC Part") { ApplicationArea = All; }
            part(Sub4; "LT NSC Part") { ApplicationArea = All; }
            part(Sub5; "LT NSC Part") { ApplicationArea = All; }
            part(Sub6; "LT NSC Part") { ApplicationArea = All; }
            part(Sub7; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78224 "LT NSC ListPlus Parts7"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
            part(Sub3; "LT NSC Part") { ApplicationArea = All; }
            part(Sub4; "LT NSC Part") { ApplicationArea = All; }
            part(Sub5; "LT NSC Part") { ApplicationArea = All; }
            part(Sub6; "LT NSC Part") { ApplicationArea = All; }
            part(Sub7; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}

// local object: the number of parts without a source table is under test.
page 78225 "LT NSC Document Parts7"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Note; Rec."Text Field") { ApplicationArea = All; }
            }
            part(Sub1; "LT NSC Part") { ApplicationArea = All; }
            part(Sub2; "LT NSC Part") { ApplicationArea = All; }
            part(Sub3; "LT NSC Part") { ApplicationArea = All; }
            part(Sub4; "LT NSC Part") { ApplicationArea = All; }
            part(Sub5; "LT NSC Part") { ApplicationArea = All; }
            part(Sub6; "LT NSC Part") { ApplicationArea = All; }
            part(Sub7; "LT NSC Part") { ApplicationArea = All; }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('OnModify:' + Rec."Text Field");
    end;
}
