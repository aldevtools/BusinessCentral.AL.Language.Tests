// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001); own tables 67702, 67703, 67704, 67705, 67706, 67707, 67708, 67709; pages 67721, 67722, 67723, 67724, 67725, 67726, 67727, 67728, 67729, 67730, 67731, 67732, 67733, 67734, 67735, 67736, 67737; codeunit 67252
// local object: the host page type, the control's relation and type, and the lookup list are what the cells vary
// Area: Lookup() on a control that is bound to a page variable and has its own TableRelation and no OnLookup (al-runner issue 12008).
// The values are those BC 27.5, 28.5 and 29.0 produced alike.
// Not measured: a Text variable that holds a value, a Variant variable, a key that is not Code, GoToKey in the handler,
//   a user part on the lookup list, a host page with Editable = false or one that is a part or a modal page.
// BC versions: 27, 28, 29

table 67702 "VLK Shade"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLK Shades";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 67703 "VLK Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('modify');
    end;
}


page 67721 "VLK Shades"
{
    PageType = List;
    SourceTable = "VLK Shade";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
        Filters: Text;
        i: Integer;
    begin
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Filters += Format(i) + ':' + Rec.GetFilters() + ' ';
        end;
        Rec.FilterGroup(0);
        Log.Add('list open filters=' + Filters + ' lookup=' + Format(CurrPage.LookupMode()) + ' editable=' + Format(CurrPage.Editable()));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('list close ' + Format(CloseAction));
    end;
}

page 67722 "VLK Other Shades"
{
    PageType = List;
    SourceTable = "VLK Shade";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
        Filters: Text;
        i: Integer;
    begin
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Filters += Format(i) + ':' + Rec.GetFilters() + ' ';
        end;
        Rec.FilterGroup(0);
        Log.Add('list open filters=' + Filters + ' lookup=' + Format(CurrPage.LookupMode()) + ' editable=' + Format(CurrPage.Editable()));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('list close ' + Format(CloseAction));
    end;
}

page 67723 "VLK Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
        }
    }

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

page 67724 "VLK Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
        }
    }

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

page 67725 "VLK Source Card"
{
    PageType = Card;
    SourceTable = "VLK Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('host get');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('host curr');
    end;

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

page 67726 "VLK Sheet"
{
    PageType = Worksheet;
    SourceTable = "VLK Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('host get');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('host curr');
    end;

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

page 67727 "VLK Held Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
        }
    }

    trigger OnOpenPage()
    begin
        Plain := 'RED';
        Trig := 'RED';
    end;

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

table 67704 "VLK Traced Ed"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLK Traced Ed";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67728 "VLK Traced Ed"
{
    PageType = List;
    SourceTable = "VLK Traced Ed";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "SH Trace";
    begin
        Inits += 1;
        Log.Add('init ' + Format(Inits));
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Opens += 1;
        Log.Add('open ' + CurrPage.ObjectId(false) + ' ' + Format(Opens) + ' ed=' + Format(CurrPage.Editable()));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('get ' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('curr ' + Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('query ' + Format(CloseAction));
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('closed ' + Format(Opens));
    end;

    var
        Inits: Integer;
        Opens: Integer;
}

table 67705 "VLK Traced RO"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLK Traced RO";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67729 "VLK Traced RO"
{
    PageType = List;
    SourceTable = "VLK Traced RO";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "SH Trace";
    begin
        Inits += 1;
        Log.Add('init ' + Format(Inits));
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Opens += 1;
        Log.Add('open ' + CurrPage.ObjectId(false) + ' ' + Format(Opens) + ' ed=' + Format(CurrPage.Editable()));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('get ' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('curr ' + Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('query ' + Format(CloseAction));
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('closed ' + Format(Opens));
    end;

    var
        Inits: Integer;
        Opens: Integer;
}

table 67706 "VLK Traced Fix"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLK Traced Fix";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67730 "VLK Traced Fix"
{
    PageType = List;
    SourceTable = "VLK Traced Fix";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "SH Trace";
    begin
        Inits += 1;
        Log.Add('init ' + Format(Inits));
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Opens += 1;
        Log.Add('open ' + CurrPage.ObjectId(false) + ' ' + Format(Opens) + ' ed=' + Format(CurrPage.Editable()));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('get ' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('curr ' + Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('query ' + Format(CloseAction));
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('closed ' + Format(Opens));
    end;

    var
        Inits: Integer;
        Opens: Integer;
}

table 67707 "VLK Pair"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLK Pairs";

    fields
    {
        field(1; "Group"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Group", "Code") { Clustered = true; }
    }
}

page 67731 "VLK Pairs"
{
    PageType = List;
    SourceTable = "VLK Pair";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Group"; Rec."Group") { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

page 67732 "VLK More Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(TracedEd; TracedEd) { ApplicationArea = All; TableRelation = "VLK Traced Ed"."Code"; }
            field(TracedRO; TracedRO) { ApplicationArea = All; TableRelation = "VLK Traced RO"."Code"; }
            field(TracedFix; TracedFix) { ApplicationArea = All; TableRelation = "VLK Traced Fix"."Code"; }
            field(PairRel; PairRel) { ApplicationArea = All; TableRelation = "VLK Pair"."Code"; }
            field(Fails; Fails)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                begin
                    Error('refused %1', Fails);
                end;
            }
            field(Gone; Gone) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
        }
    }

    trigger OnOpenPage()
    begin
        Gone := 'NONE';
    end;

    var
        TracedEd: Code[10];
        TracedRO: Code[10];
        TracedFix: Code[10];
        PairRel: Code[10];
        Fails: Code[10];
        Gone: Code[10];
}

table 67708 "VLK Rich"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLK Rich List";
    DataCaptionFields = "Code", Name;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Indent; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67733 "VLK Rich Card"
{
    PageType = Card;
    SourceTable = "VLK Rich";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
        }
    }
}

page 67734 "VLK Rich List"
{
    PageType = List;
    SourceTable = "VLK Rich";
    ApplicationArea = All;
    UsageCategory = None;
    CardPageId = "VLK Rich Card";
    Editable = false;
    DataCaptionFields = "Code";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Indentation;
                IndentationControls = Name;
                field("Code"; Rec."Code") { ApplicationArea = All; StyleExpr = Style; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Indent; Rec.Indent) { ApplicationArea = All; Visible = false; }
            }
        }
        area(FactBoxes)
        {
            systempart(Links; Links) { ApplicationArea = RecordLinks; Visible = false; }
            systempart(Notes; Notes) { ApplicationArea = Notes; }
        }
    }

    actions
    {
        area(Navigation)
        {
            group(Rich)
            {
                action(OpenCard)
                {
                    ApplicationArea = All;
                    RunObject = page "VLK Rich Card";
                    RunPageLink = "Code" = field("Code");
                }
                action(Logged)
                {
                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        Log: Codeunit "SH Trace";
                    begin
                        Log.Add('action');
                    end;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Indentation := Rec.Indent;
        Style := 'Strong';
        Log.Add('get ' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('curr ' + Rec."Code");
    end;

    var
        Indentation: Integer;
        Style: Text;
}

page 67735 "VLK Rich Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(RichRel; RichRel) { ApplicationArea = All; TableRelation = "VLK Rich"; }
        }
    }

    var
        RichRel: Code[10];
}

table 67709 "VLK Mode"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLK Mode";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67736 "VLK Mode"
{
    PageType = List;
    SourceTable = "VLK Mode";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('get ' + Format(CurrPage.LookupMode()));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('query ' + Format(CurrPage.LookupMode()));
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('closed ' + Format(CurrPage.LookupMode()));
    end;
}

page 67737 "VLK Group Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Grouped; Grouped) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            }
            field(ModeRel; ModeRel) { ApplicationArea = All; TableRelation = "VLK Mode"."Code"; }
        }
    }

    var
        Grouped: Code[10];
        ModeRel: Code[10];
}

codeunit 67252 "VLK Variable Lookup"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Act: Text;
        Seen: Text;
        Handled: Text;

    local procedure Initialize()
    var
        Shade: Record "VLK Shade";
        Host: Record "VLK Host";
    begin
        Shade.DeleteAll();
        Host.DeleteAll();
        AddShade('BLUE', 'Sky');
        AddShade('RED', 'Fire');
        AddShade('TEAL', 'Sea');
        Host."No." := 'H1';
        Host.Insert();
        Log.Reset();
        Clear(Observer);
        Seen := '';
        Act := '';
        Handled := '';
    end;

    local procedure AddShade(NewCode: Code[10]; NewName: Text[30])
    var
        Shade: Record "VLK Shade";
    begin
        Shade."Code" := NewCode;
        Shade.Name := NewName;
        Shade.Insert();
    end;

    // CLAIM: Lookup() on a page variable control with its own TableRelation opens the related list, and OK writes the row the handler stands on.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardVariableOkFirstRow_WritesIt()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok1';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardVariableOkFirstRow_WritesIt', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardVariableOkFirstRow_WritesIt', 'outcome=ok, value=BLUE list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: OK after moving to the second row writes that row to the page variable.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardVariableOkSecondRow_WritesIt()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardVariableOkSecondRow_WritesIt', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardVariableOkSecondRow_WritesIt', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: Cancel on the lookup list leaves the page variable unchanged.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardVariableCancel_WritesNothing()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'cancel';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardVariableCancel_WritesNothing', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardVariableCancel_WritesNothing', 'outcome=ok, value= list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    // CLAIM: Close() on the lookup list writes the row the handler stands on.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardVariableClose_WritesTheRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'close';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardVariableClose_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardVariableClose_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    // CLAIM: A handler that returns without closing writes the row it stands on.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardVariableHandlerReturns_WritesTheRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'return';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardVariableHandlerReturns_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardVariableHandlerReturns_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    // CLAIM: A second lookup opens on the row that holds the variable value.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardVariableTwice_OpensOnHeldRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardVariableTwice_OpensOnHeldRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardVariableTwice_OpensOnHeldRow', 'outcome=ok,ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No;at=RED rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: A card opened with OpenView writes the picked row to the variable.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardOpenView_WritesTheRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenViewCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardOpenView_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardOpenView_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: An empty lookup list has no OK action, and the blank variable stays blank.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardNoRows_OffersNoOk()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        DeleteShades();
        Act := 'okhere';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardNoRows_OffersNoOk', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardNoRows_OffersNoOk', 'outcome=ok, value= list=at= rows= editable=No;ok error The built-in action = OK is not found on the page.; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    // CLAIM: A relation that names only the table writes the primary key value.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_RelationNamesTableOnly_WritesTheKey()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardTableOnly(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.TableOnly.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_RelationNamesTableOnly_WritesTheKey', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_RelationNamesTableOnly_WritesTheKey', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: A pick runs OnAfterLookup with the old value, then OnValidate with the new one.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_ControlTriggersOk_AfterLookupThenValidate()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_ControlTriggersOk_AfterLookupThenValidate', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ControlTriggersOk_AfterLookupThenValidate', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;afterlookup RED value=;validate RED;');
        Observer.Verify();
    end;

    // CLAIM: Cancel runs neither OnAfterLookup nor OnValidate.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_ControlTriggersCancel_RunsNone()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'cancel';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_ControlTriggersCancel_RunsNone', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ControlTriggersCancel_RunsNone', 'outcome=ok, value= list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    // CLAIM: A Code variable longer than the related key takes the picked value.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_LongerCodeVariable_WritesTheRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardLonger(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Longer.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_LongerCodeVariable_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_LongerCodeVariable_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: A picked value longer than the variable raises.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_ShorterVariableLongValue_Raises()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok1';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardShorter(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Shorter.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_ShorterVariableLongValue_Raises', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ShorterVariableLongValue_Raises', 'outcome=Validation error for Field: Shorter,  Message = ''The length of the string is 4, but it must be less than or equal to 3 characters. Value: BLUE'', value= list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: A picked value that fits a shorter variable is written.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_ShorterVariableFittingValue_Writes()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardShorter(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Shorter.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_ShorterVariableFittingValue_Writes', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ShorterVariableFittingValue_Writes', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: A blank Text variable takes the picked key value.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_TextVariable_WritesTheRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardTextVar(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.TextVar.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_TextVariable_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_TextVariable_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: A lookup over a relation to a field outside the key raises.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_RelationOnNonKeyField_Raises()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardNameRel(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.NameRel.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_RelationOnNonKeyField_Raises', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_RelationOnNonKeyField_Raises', 'outcome=Validation error for Field: NameRel,  Message = ''The following field must be included into the table''s primary key: Field: Name Table: VLK Shade'', value= list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: A control with Editable = false is still written by the pick.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_NotEditableControl_WritesTheRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardLocked(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Locked.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_NotEditableControl_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_NotEditableControl_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: A control with Enabled = false is still written by the pick.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_DisabledControl_WritesTheRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardDisabled(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Disabled.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_DisabledControl_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_DisabledControl_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: The control LookupPageId decides which list opens.
    [Test]
    [HandlerFunctions('PickOther')]
    procedure TestField_Lookup_ControlLookupPageId_OpensThatList()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardOtherList(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.OtherList.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_ControlLookupPageId_OpensThatList', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ControlLookupPageId_OpensThatList', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: On a StandardDialog the pick writes the variable.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_StandardDialog_WritesTheRow()
    var
        P: TestPage "VLK Dialog";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditDialog(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupDialogPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseDialog(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_StandardDialog_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_StandardDialog_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: On a StandardDialog a pick runs OnAfterLookup, then OnValidate.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_StandardDialogTriggers_AfterLookupThenValidate()
    var
        P: TestPage "VLK Dialog";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditDialog(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupDialogTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseDialog(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_StandardDialogTriggers_AfterLookupThenValidate', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_StandardDialogTriggers_AfterLookupThenValidate', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;afterlookup RED value=;validate RED;');
        Observer.Verify();
    end;

    // CLAIM: On a card with a source table the pick writes the variable.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardWithSourceTable_WritesTheRow()
    var
        P: TestPage "VLK Source Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditSourceCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSourceCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseSourceCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardWithSourceTable_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardWithSourceTable_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=host get;host curr;list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: On a card with a source table a pick runs OnAfterLookup and OnValidate.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardWithSourceTableTriggers_RunsBoth()
    var
        P: TestPage "VLK Source Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditSourceCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSourceCardTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseSourceCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardWithSourceTableTriggers_RunsBoth', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardWithSourceTableTriggers_RunsBoth', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=host get;host curr;list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;afterlookup RED value=;validate RED;');
        Observer.Verify();
    end;

    // CLAIM: On a card with a source table opened with OpenView the pick writes the variable.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_CardWithSourceTableView_WritesTheRow()
    var
        P: TestPage "VLK Source Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenViewSourceCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSourceCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseSourceCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_CardWithSourceTableView_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_CardWithSourceTableView_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=host get;host curr;list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: On a Worksheet the pick writes the variable.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_Worksheet_WritesTheRow()
    var
        P: TestPage "VLK Sheet";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditSheet(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSheetPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseSheet(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_Worksheet_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_Worksheet_WritesTheRow', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=host get;host get;host curr;list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: On a Worksheet a pick runs OnAfterLookup, then OnValidate.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_WorksheetTriggers_AfterLookupThenValidate()
    var
        P: TestPage "VLK Sheet";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditSheet(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSheetTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseSheet(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_WorksheetTriggers_AfterLookupThenValidate', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_WorksheetTriggers_AfterLookupThenValidate', 'outcome=ok, value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=host get;host get;host curr;list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;afterlookup RED value=;validate RED;');
        Observer.Verify();
    end;

    // CLAIM: The lookup list opens on the row that holds the variable value.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_HeldValue_OpensOnItsRow()
    var
        P: TestPage "VLK Held Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        if not OpenEditHeldCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupHeldCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseHeldCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_HeldValue_OpensOnItsRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_HeldValue_OpensOnItsRow', 'outcome=ok, value=TEAL list=at=RED rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    // CLAIM: With a held value OnAfterLookup sees the old value and OnValidate the new one.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_HeldValueTriggers_SeeOldThenNew()
    var
        P: TestPage "VLK Held Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        if not OpenEditHeldCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupHeldCardTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseHeldCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_HeldValueTriggers_SeeOldThenNew', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_HeldValueTriggers_SeeOldThenNew', 'outcome=ok, value=TEAL list=at=RED rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;afterlookup TEAL value=RED;validate TEAL;');
        Observer.Verify();
    end;

    // CLAIM: Cancel keeps the value the variable held.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_HeldValueCancel_KeepsIt()
    var
        P: TestPage "VLK Held Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'cancel';
        if not OpenEditHeldCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupHeldCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseHeldCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('TestField_Lookup_HeldValueCancel_KeepsIt', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_HeldValueCancel_KeepsIt', 'outcome=ok, value=RED list=at=RED rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure Pick(var L: TestPage "VLK Shades")
    var
        At: Text;
        Rows: Text;
    begin
        if not TryReadPick(L, At) then
            At := 'error ' + GetLastErrorText();
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
        Seen += 'at=' + At + ' rows=' + Rows + ' editable=' + Format(L.Editable()) + ';';
        case Act of
            'ok1':
                begin
                    L.First();
                    L.OK().Invoke();
                end;
            'ok2':
                begin
                    L.First();
                    L.Next();
                    L.OK().Invoke();
                end;
            'okhere':
                // OK on the row where the walk above ended (the last row), not on the row the lookup opened on.
                if not TryOkPick(L) then
                    Seen += 'ok error ' + GetLastErrorText() + ';';
            'cancel':
                begin
                    L.First();
                    L.Next();
                    L.Cancel().Invoke();
                end;
            'close':
                begin
                    L.First();
                    L.Next();
                    L.Close();
                end;
            'return':
                begin
                    L.First();
                    L.Next();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryOkPick(var L: TestPage "VLK Shades")
    begin
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PickOther(var L: TestPage "VLK Other Shades")
    var
        At: Text;
        Rows: Text;
    begin
        if not TryReadPickOther(L, At) then
            At := 'error ' + GetLastErrorText();
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
        Seen += 'at=' + At + ' rows=' + Rows + ' editable=' + Format(L.Editable()) + ';';
        case Act of
            'ok1':
                begin
                    L.First();
                    L.OK().Invoke();
                end;
            'ok2':
                begin
                    L.First();
                    L.Next();
                    L.OK().Invoke();
                end;
            'okhere':
                // OK on the row where the walk above ended (the last row), not on the row the lookup opened on.
                if not TryOkPickOther(L) then
                    Seen += 'ok error ' + GetLastErrorText() + ';';
            'cancel':
                begin
                    L.First();
                    L.Next();
                    L.Cancel().Invoke();
                end;
            'close':
                begin
                    L.First();
                    L.Next();
                    L.Close();
                end;
            'return':
                begin
                    L.First();
                    L.Next();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryOkPickOther(var L: TestPage "VLK Other Shades")
    begin
        L.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryLookupCardPlain(var P: TestPage "VLK Card")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardTableOnly(var P: TestPage "VLK Card")
    begin
        P.TableOnly.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardTrig(var P: TestPage "VLK Card")
    begin
        P.Trig.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardLonger(var P: TestPage "VLK Card")
    begin
        P.Longer.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardShorter(var P: TestPage "VLK Card")
    begin
        P.Shorter.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardTextVar(var P: TestPage "VLK Card")
    begin
        P.TextVar.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardNameRel(var P: TestPage "VLK Card")
    begin
        P.NameRel.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardLocked(var P: TestPage "VLK Card")
    begin
        P.Locked.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardDisabled(var P: TestPage "VLK Card")
    begin
        P.Disabled.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardOtherList(var P: TestPage "VLK Card")
    begin
        P.OtherList.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupDialogPlain(var P: TestPage "VLK Dialog")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupDialogTrig(var P: TestPage "VLK Dialog")
    begin
        P.Trig.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupSourceCardPlain(var P: TestPage "VLK Source Card")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupSourceCardTrig(var P: TestPage "VLK Source Card")
    begin
        P.Trig.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupSheetPlain(var P: TestPage "VLK Sheet")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupSheetTrig(var P: TestPage "VLK Sheet")
    begin
        P.Trig.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupHeldCardPlain(var P: TestPage "VLK Held Card")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryReadPick(var L: TestPage "VLK Shades"; var At: Text)
    begin
        At := L."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadPickOther(var L: TestPage "VLK Other Shades"; var At: Text)
    begin
        At := L."Code".Value();
    end;

    [TryFunction]
    local procedure CloseCard(var P: TestPage "VLK Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure CloseDialog(var P: TestPage "VLK Dialog")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure CloseHeldCard(var P: TestPage "VLK Held Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure CloseSheet(var P: TestPage "VLK Sheet")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure CloseSourceCard(var P: TestPage "VLK Source Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure OpenEditCard(var P: TestPage "VLK Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenEditDialog(var P: TestPage "VLK Dialog")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenEditHeldCard(var P: TestPage "VLK Held Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenEditSheet(var P: TestPage "VLK Sheet")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenEditSourceCard(var P: TestPage "VLK Source Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenViewCard(var P: TestPage "VLK Card")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure OpenViewSourceCard(var P: TestPage "VLK Source Card")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryLookupHeldCardTrig(var P: TestPage "VLK Held Card")
    begin
        P.Trig.Lookup();
    end;

    local procedure DeleteShades()
    var
        Shade: Record "VLK Shade";
    begin
        Shade.DeleteAll();
    end;

    // CLAIM: An editable lookup list runs OnInit and OnOpenPage on two page instances.
    [Test]
    [HandlerFunctions('TracedEd')]
    procedure TestField_Lookup_EditableList_OpensTwoInstances()
    var
        P: TestPage "VLK More Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        AddMore();
        Act := '';
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupTraced_Ed(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.TracedEd.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_EditableList_OpensTwoInstances', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_EditableList_OpensTwoInstances', 'outcome=ok value=A list= log=init 1;open Page 67728 1 ed=Yes;init 1;open Page 67728 1 ed=No;get A;get B;get A;get A;curr A;handler;query LookupOK;closed 1;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupTraced_Ed(var P: TestPage "VLK More Card")
    begin
        P.TracedEd.Lookup();
    end;

    // CLAIM: A read-only lookup list runs OnInit and OnOpenPage on two page instances.
    [Test]
    [HandlerFunctions('TracedRO')]
    procedure TestField_Lookup_ReadOnlyList_OpensTwoInstances()
    var
        P: TestPage "VLK More Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        AddMore();
        Act := '';
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupTraced_RO(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.TracedRO.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_ReadOnlyList_OpensTwoInstances', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ReadOnlyList_OpensTwoInstances', 'outcome=ok value=A list= log=init 1;open Page 67729 1 ed=No;init 1;open Page 67729 1 ed=No;get A;get B;get A;get A;curr A;handler;query LookupOK;closed 1;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupTraced_RO(var P: TestPage "VLK More Card")
    begin
        P.TracedRO.Lookup();
    end;

    // CLAIM: A lookup list that allows no insert, modify or delete runs OnInit and OnOpenPage on two page instances.
    [Test]
    [HandlerFunctions('TracedFix')]
    procedure TestField_Lookup_FixedList_OpensTwoInstances()
    var
        P: TestPage "VLK More Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        AddMore();
        Act := '';
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupTraced_Fix(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.TracedFix.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_FixedList_OpensTwoInstances', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_FixedList_OpensTwoInstances', 'outcome=ok value=A list= log=init 1;open Page 67730 1 ed=No;init 1;open Page 67730 1 ed=No;get A;get B;get A;get A;curr A;handler;query LookupOK;closed 1;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupTraced_Fix(var P: TestPage "VLK More Card")
    begin
        P.TracedFix.Lookup();
    end;

    // CLAIM: A relation to the second key field writes that field of the picked row.
    [Test]
    [HandlerFunctions('PickPair')]
    procedure TestField_Lookup_SecondKeyField_WritesThatField()
    var
        P: TestPage "VLK More Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        AddMore();
        Act := 'ok2';
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupPair_Ok2(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.PairRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_SecondKeyField_WritesThatField', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_SecondKeyField_WritesThatField', 'outcome=ok value=TWO list=rows=G1/ONE,G2/TWO,; log=');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupPair_Ok2(var P: TestPage "VLK More Card")
    begin
        P.PairRel.Lookup();
    end;

    // CLAIM: An error in OnValidate comes out of the lookup and the variable is not written.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_ValidateRaises_ComesOutAndWritesNothing()
    var
        P: TestPage "VLK More Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        AddMore();
        Act := 'ok2';
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupValidate_Error(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Fails.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_ValidateRaises_ComesOutAndWritesNothing', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ValidateRaises_ComesOutAndWritesNothing', 'outcome=Validation error for Field: Fails,  Message = ''refused RED'' value= list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupValidate_Error(var P: TestPage "VLK More Card")
    begin
        P.Fails.Lookup();
    end;

    // CLAIM: A held value that has no row opens the list on its first row.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_HeldValueWithoutRow_OpensOnFirstRow()
    var
        P: TestPage "VLK More Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        AddMore();
        Act := 'okhere';
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupHeld_NoRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Gone.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_HeldValueWithoutRow_OpensOnFirstRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_HeldValueWithoutRow_OpensOnFirstRow', 'outcome=ok value=TEAL list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupHeld_NoRow(var P: TestPage "VLK More Card")
    begin
        P.Gone.Lookup();
    end;

    // CLAIM: On a page run by code and trapped the pick writes the variable.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_PageRunByCode_WritesTheRow()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        AddMore();
        Act := 'ok2';
        P.Trap();
        Page.Run(Page::"VLK Card");
        Log.Reset();
        ClearLastError();
        if TryLookupCodeRun_Plain(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Plain.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_PageRunByCode_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_PageRunByCode_WritesTheRow', 'outcome=ok value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupCodeRun_Plain(var P: TestPage "VLK Card")
    begin
        P.Plain.Lookup();
    end;

    [ModalPageHandler]
    procedure TracedEd(var L: TestPage "VLK Traced Ed")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('handler');
        L.First();
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TracedRO(var L: TestPage "VLK Traced RO")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('handler');
        L.First();
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TracedFix(var L: TestPage "VLK Traced Fix")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('handler');
        L.First();
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PickPair(var L: TestPage "VLK Pairs")
    var
        Rows: Text;
    begin
        if L.First() then
            repeat
                Rows += L."Group".Value() + '/' + L."Code".Value() + ',';
            until not L.Next();
        Seen += 'rows=' + Rows + ';';
        L.First();
        L.Next();
        L.OK().Invoke();
    end;

    local procedure AddMore()
    var
        Ed: Record "VLK Traced Ed";
        RO: Record "VLK Traced RO";
        Fix: Record "VLK Traced Fix";
        Pair: Record "VLK Pair";
    begin
        Ed.DeleteAll();
        RO.DeleteAll();
        Fix.DeleteAll();
        Pair.DeleteAll();
        Ed."Code" := 'A';
        Ed.Insert();
        Ed."Code" := 'B';
        Ed.Insert();
        RO."Code" := 'A';
        RO.Insert();
        RO."Code" := 'B';
        RO.Insert();
        Fix."Code" := 'A';
        Fix.Insert();
        Fix."Code" := 'B';
        Fix.Insert();
        AddPair('G1', 'ONE');
        AddPair('G2', 'TWO');
    end;

    local procedure AddPair(NewGroup: Code[10]; NewCode: Code[10])
    var
        Pair: Record "VLK Pair";
    begin
        Pair."Group" := NewGroup;
        Pair."Code" := NewCode;
        Pair.Insert();
    end;

    // CLAIM: A lookup list with actions, system parts and row triggers writes the picked row.
    [Test]
    [HandlerFunctions('PickRich')]
    procedure TestField_Lookup_ListWithActionsAndTriggers_WritesTheRow()
    var
        P: TestPage "VLK Rich Host";
        Value: Text;
    begin
        Initialize();
        AddRich();
        P.OpenEdit();
        Log.Reset();
        P.RichRel.Lookup();
        Value := P.RichRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_ListWithActionsAndTriggers_WritesTheRow', 'value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ListWithActionsAndTriggers_WritesTheRow', 'value=R2 list=rows=R1,R2,; log=get R1;get R2;get R1;get R1;curr R1;get R2;get R2;curr R2;get R1;get R1;curr R1;get R2;get R2;curr R2;');
        Observer.Verify();
    end;

    // CLAIM: A handler error comes out of the lookup, and the row the handler stood on is still written.
    [Test]
    [HandlerFunctions('PickError')]
    procedure TestField_Lookup_HandlerRaises_WritesRowAndRaises()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode() + ' ' + GetLastErrorText();
        Value := P.Plain.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_HandlerRaises_WritesRowAndRaises', 'outcome=' + Outcome + ' value=' + Value + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_HandlerRaises_WritesRowAndRaises', 'outcome=TestWrapped:Dialog handler stops value=RED log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupCancel;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure PickRich(var L: TestPage "VLK Rich List")
    var
        Rows: Text;
    begin
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
        Seen += 'rows=' + Rows + ';';
        L.First();
        L.Next();
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PickError(var L: TestPage "VLK Shades")
    begin
        L.First();
        L.Next();
        Error('handler stops');
    end;

    // CLAIM: A control inside a group with only a caption is written by the pick.
    [Test]
    [HandlerFunctions('Pick')]
    procedure TestField_Lookup_ControlInAGroup_WritesTheRow()
    var
        P: TestPage "VLK Group Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupGrouped(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Grouped.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_ControlInAGroup_WritesTheRow', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ControlInAGroup_WritesTheRow', 'outcome=ok value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupGrouped(var P: TestPage "VLK Group Card")
    begin
        P.Grouped.Lookup();
    end;

    // CLAIM: CurrPage.LookupMode() is No in the row and close triggers of the lookup list.
    [Test]
    [HandlerFunctions('PickMode')]
    procedure TestField_Lookup_ListReadsLookupMode_InRowAndCloseTriggers()
    var
        P: TestPage "VLK Group Card";
        Mode: Record "VLK Mode";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Mode.DeleteAll();
        Mode."Code" := 'M1';
        Mode.Insert();
        P.OpenEdit();
        Log.Reset();
        ClearLastError();
        if TryLookupMode(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.ModeRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_ListReadsLookupMode_InRowAndCloseTriggers', 'outcome=' + Outcome + ' value=' + Value + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_ListReadsLookupMode_InRowAndCloseTriggers', 'outcome=ok value=M1 log=get No;query No;closed No;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLookupMode(var P: TestPage "VLK Group Card")
    begin
        P.ModeRel.Lookup();
    end;

    [ModalPageHandler]
    procedure PickMode(var L: TestPage "VLK Mode")
    begin
        L.First();
        L.OK().Invoke();
    end;

    // CLAIM: On a page run into a PageHandler the pick writes the variable.
    [Test]
    [HandlerFunctions('RunCard,Pick')]
    procedure TestField_Lookup_PageHandlerRun_WritesTheRow()
    begin
        Initialize();
        Act := 'ok2';
        Page.Run(Page::"VLK Group Card");
        Observer.Observe('TestField_Lookup_PageHandlerRun_WritesTheRow', Handled + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Expect('TestField_Lookup_PageHandlerRun_WritesTheRow', 'outcome=ok value=RED list=at=BLUE rows=BLUE,RED,TEAL, editable=No; log=list open filters= lookup=No editable=Yes;list open filters= lookup=No editable=No;list close LookupOK;');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunCard(var P: TestPage "VLK Group Card")
    begin
        Log.Reset();
        ClearLastError();
        if TryLookupGrouped(P) then
            Handled := 'outcome=ok'
        else
            Handled := 'outcome=' + GetLastErrorText();
        Handled += ' value=' + P.Grouped.Value();
    end;

    local procedure AddRich()
    var
        Rich: Record "VLK Rich";
    begin
        Rich.DeleteAll();
        Rich."Code" := 'R1';
        Rich.Insert();
        Rich."Code" := 'R2';
        Rich.Indent := 1;
        Rich.Insert();
    end;
}
