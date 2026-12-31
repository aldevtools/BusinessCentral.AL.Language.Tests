page 65317 "LT CLV T0"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage() begin Log.Doc('OnOpenPage', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

page 65318 "LT CLV T0R"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage() begin Log.Doc('OnOpenPage', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

page 65319 "LT CLV R0"
{
    PageType = Card;
    SourceTable = "LT CLV Host";
    SourceTableView = where(Kind = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage() begin Log.Hst('OnOpenPage', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Hst('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Hst('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Hst('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Hst(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

page 65320 "LT CLV R0R"
{
    PageType = Card;
    SourceTable = "LT CLV Host";
    SourceTableView = where(Kind = filter(Order));
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage() begin Log.Hst('OnOpenPage', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Hst('OnNewRecord', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Hst('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Hst('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Hst(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

page 65321 "LT CLV V1"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Doc('page:OnValidate', Rec); end; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

pageextension 65315"LT CLV V1 Ext" extends "LT CLV V1"
{
    layout
    {
        modify(Sell)
        {
            trigger OnBeforeValidate() begin XLog.Doc('ext:OnBeforeValidate', Rec); end;
            trigger OnAfterValidate() begin XLog.Doc('ext:OnAfterValidate', Rec); end;
        }
    }

    var
        XLog: Codeunit "LT CLV Log";
}

page 65322 "LT CLV V2"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

pageextension 65316"LT CLV V2 Ext" extends "LT CLV V2"
{
    layout
    {
        modify(Sell)
        {
            trigger OnBeforeValidate() begin XLog.Doc('ext:OnBeforeValidate', Rec); end;
            trigger OnAfterValidate() begin XLog.Doc('ext:OnAfterValidate', Rec); end;
        }
    }

    var
        XLog: Codeunit "LT CLV Log";
}

page 65323 "LT CLV V3"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Doc('page:OnValidate', Rec); end; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

page 65324 "LT CLV V4"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

page 65325 "LT CLV V5"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Doc('page:OnValidate', Rec); end; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

pageextension 65317"LT CLV V5 Ext" extends "LT CLV V5"
{
    layout
    {
        modify(Sell)
        {
            trigger OnBeforeValidate() begin XLog.Doc('ext:OnBeforeValidate', Rec); end;
            trigger OnAfterValidate() begin XLog.Doc('ext:OnAfterValidate', Rec); end;
        }
    }

    var
        XLog: Codeunit "LT CLV Log";
}

// V6: the own OnValidate closes the page.
page 65326 "LT CLV V6"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.")
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Doc('page:OnValidate', Rec);
                    CurrPage.Close();
                    Log.Add('after CurrPage.Close');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;
    trigger OnClosePage() begin Log.Doc('OnClosePage', Rec); end;

    var
        Log: Codeunit "LT CLV Log";
}

page 65327 "LT CLV V7"
{
    PageType = Card;
    SourceTable = "LT CLV Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Doc('page:OnValidate', Rec); end; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('OnInsertRecord', Rec); exit(true); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('OnAfterGetCurrRecord', Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Doc(StrSubstNo('OnQueryClosePage(%1)', CloseAction), Rec); exit(true); end;

    var
        Log: Codeunit "LT CLV Log";
}

codeunit 65316 "LT CLV Subs"
{
    var
        Log: Codeunit "LT CLV Log";

    [EventSubscriber(ObjectType::Page, Page::"LT CLV V3", 'OnBeforeValidateEvent', 'Sell', false, false)]
    local procedure V3Before(var Rec: Record "LT CLV Doc")
    begin
        Log.Doc('sub:OnBeforeValidate', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CLV V3", 'OnAfterValidateEvent', 'Sell', false, false)]
    local procedure V3After(var Rec: Record "LT CLV Doc")
    begin
        Log.Doc('sub:OnAfterValidate', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CLV V4", 'OnBeforeValidateEvent', 'Sell', false, false)]
    local procedure V4Before(var Rec: Record "LT CLV Doc")
    begin
        Log.Doc('sub:OnBeforeValidate', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CLV V4", 'OnAfterValidateEvent', 'Sell', false, false)]
    local procedure V4After(var Rec: Record "LT CLV Doc")
    begin
        Log.Doc('sub:OnAfterValidate', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CLV V5", 'OnBeforeValidateEvent', 'Sell', false, false)]
    local procedure V5Before(var Rec: Record "LT CLV Doc")
    begin
        Log.Doc('sub:OnBeforeValidate', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT CLV V5", 'OnAfterValidateEvent', 'Sell', false, false)]
    local procedure V5After(var Rec: Record "LT CLV Doc")
    begin
        Log.Doc('sub:OnAfterValidate', Rec);
    end;
}
