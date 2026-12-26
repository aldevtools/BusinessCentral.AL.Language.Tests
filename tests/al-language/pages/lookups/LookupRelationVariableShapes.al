// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160); own tables 67716, 67717, 67718, 67719; pages 67744, 67745, 67746, 67747, 67748, 67749, 67750, 67751, 67752, 67753, 67754, 67755, 67756, 67757, 67758; codeunit 67254
// local object: the lookup list's OnOpenPage and tree properties, and the host's shape, are what the cells vary
// Area: Lookup() on a page variable control with its own TableRelation (al-runner issue 12008): the shapes
//   LookupRelationVariable.al does not reach.
// Observe round: every cell ends in Finish().
// BC versions: 27, 28, 29

table 67716 "VLS Shade"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLS Shades";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Blocked; Boolean) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 67717 "VLS Host"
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
}

table 67718 "VLS Pair"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLS Pairs";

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

table 67719 "VLS Tree"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLS Trees";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Indent; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67744 "VLS Shades"
{
    PageType = List;
    SourceTable = "VLS Shade";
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
}

page 67745 "VLS Filtered"
{
    PageType = List;
    SourceTable = "VLS Shade";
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
    begin
        Rec.SetRange(Blocked, false);
    end;
}

page 67746 "VLS Keyed"
{
    PageType = List;
    SourceTable = "VLS Shade";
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
    begin
        Rec.SetCurrentKey(Name);
    end;
}

page 67747 "VLS Lasted"
{
    PageType = List;
    SourceTable = "VLS Shade";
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
    begin
        if Rec.FindLast() then;
    end;
}

page 67748 "VLS Pairs"
{
    PageType = List;
    SourceTable = "VLS Pair";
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

page 67749 "VLS Trees"
{
    PageType = List;
    SourceTable = "VLS Tree";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                IndentationColumn = Rec.Indent;
                IndentationControls = "Code";
                ShowAsTree = true;
                TreeInitialState = CollapseAll;

                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

page 67750 "VLS Lines"
{
    PageType = ListPart;
    SourceTable = "VLS Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

page 67751 "VLS Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            field(FilterRel; FilterRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Filtered"; }
            field(KeyRel; KeyRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Keyed"; }
            field(LastRel; LastRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Lasted"; }
            field(GroupRel; GroupRel) { ApplicationArea = All; TableRelation = "VLS Pair"."Group"; }
            field(TreeRel; TreeRel) { ApplicationArea = All; TableRelation = "VLS Tree"."Code"; }
            field(TextRel; TextRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
        }
    }

    var
        Plain: Code[10];
        FilterRel: Code[10];
        KeyRel: Code[10];
        LastRel: Code[10];
        GroupRel: Code[10];
        TreeRel: Code[10];
        TextRel: Text[50];
}

page 67752 "VLS Source Card"
{
    PageType = Card;
    SourceTable = "VLS Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            field(FilterRel; FilterRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Filtered"; }
            field(KeyRel; KeyRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Keyed"; }
            field(LastRel; LastRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Lasted"; }
            field(GroupRel; GroupRel) { ApplicationArea = All; TableRelation = "VLS Pair"."Group"; }
            field(TreeRel; TreeRel) { ApplicationArea = All; TableRelation = "VLS Tree"."Code"; }
            field(TextRel; TextRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
        }
    }

    var
        Plain: Code[10];
        FilterRel: Code[10];
        KeyRel: Code[10];
        LastRel: Code[10];
        GroupRel: Code[10];
        TreeRel: Code[10];
        TextRel: Text[50];
}

page 67753 "VLS Part Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            field(FilterRel; FilterRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Filtered"; }
            field(KeyRel; KeyRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Keyed"; }
            field(LastRel; LastRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Lasted"; }
            field(GroupRel; GroupRel) { ApplicationArea = All; TableRelation = "VLS Pair"."Group"; }
            field(TreeRel; TreeRel) { ApplicationArea = All; TableRelation = "VLS Tree"."Code"; }
            field(TextRel; TextRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            part(Lines; "VLS Lines") { ApplicationArea = All; }
        }
    }

    var
        Plain: Code[10];
        FilterRel: Code[10];
        KeyRel: Code[10];
        LastRel: Code[10];
        GroupRel: Code[10];
        TreeRel: Code[10];
        TextRel: Text[50];
}

page 67754 "VLS Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            field(FilterRel; FilterRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Filtered"; }
            field(KeyRel; KeyRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Keyed"; }
            field(LastRel; LastRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Lasted"; }
            field(GroupRel; GroupRel) { ApplicationArea = All; TableRelation = "VLS Pair"."Group"; }
            field(TreeRel; TreeRel) { ApplicationArea = All; TableRelation = "VLS Tree"."Code"; }
            field(TextRel; TextRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
        }
    }

    var
        Plain: Code[10];
        FilterRel: Code[10];
        KeyRel: Code[10];
        LastRel: Code[10];
        GroupRel: Code[10];
        TreeRel: Code[10];
        TextRel: Text[50];
}

page 67755 "VLS Sheet"
{
    PageType = Worksheet;
    SourceTable = "VLS Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            field(FilterRel; FilterRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Filtered"; }
            field(KeyRel; KeyRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Keyed"; }
            field(LastRel; LastRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Lasted"; }
            field(GroupRel; GroupRel) { ApplicationArea = All; TableRelation = "VLS Pair"."Group"; }
            field(TreeRel; TreeRel) { ApplicationArea = All; TableRelation = "VLS Tree"."Code"; }
            field(TextRel; TextRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
        }
    }

    var
        Plain: Code[10];
        FilterRel: Code[10];
        KeyRel: Code[10];
        LastRel: Code[10];
        GroupRel: Code[10];
        TreeRel: Code[10];
        TextRel: Text[50];
}

page 67756 "VLS Locked Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            field(FilterRel; FilterRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Filtered"; }
            field(KeyRel; KeyRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Keyed"; }
            field(LastRel; LastRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Lasted"; }
            field(GroupRel; GroupRel) { ApplicationArea = All; TableRelation = "VLS Pair"."Group"; }
            field(TreeRel; TreeRel) { ApplicationArea = All; TableRelation = "VLS Tree"."Code"; }
            field(TextRel; TextRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        Plain: Code[10];
        FilterRel: Code[10];
        KeyRel: Code[10];
        LastRel: Code[10];
        GroupRel: Code[10];
        TreeRel: Code[10];
        TextRel: Text[50];
}

page 67757 "VLS Locked Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            field(FilterRel; FilterRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Filtered"; }
            field(KeyRel; KeyRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Keyed"; }
            field(LastRel; LastRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Lasted"; }
            field(GroupRel; GroupRel) { ApplicationArea = All; TableRelation = "VLS Pair"."Group"; }
            field(TreeRel; TreeRel) { ApplicationArea = All; TableRelation = "VLS Tree"."Code"; }
            field(TextRel; TextRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        Plain: Code[10];
        FilterRel: Code[10];
        KeyRel: Code[10];
        LastRel: Code[10];
        GroupRel: Code[10];
        TreeRel: Code[10];
        TextRel: Text[50];
}

page 67758 "VLS Locked Sheet"
{
    PageType = Worksheet;
    SourceTable = "VLS Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
            field(FilterRel; FilterRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Filtered"; }
            field(KeyRel; KeyRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Keyed"; }
            field(LastRel; LastRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; LookupPageId = "VLS Lasted"; }
            field(GroupRel; GroupRel) { ApplicationArea = All; TableRelation = "VLS Pair"."Group"; }
            field(TreeRel; TreeRel) { ApplicationArea = All; TableRelation = "VLS Tree"."Code"; }
            field(TextRel; TextRel) { ApplicationArea = All; TableRelation = "VLS Shade"."Code"; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        Plain: Code[10];
        FilterRel: Code[10];
        KeyRel: Code[10];
        LastRel: Code[10];
        GroupRel: Code[10];
        TreeRel: Code[10];
        TextRel: Text[50];
}

codeunit 67254 "VLS Lookup Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        Handled: Text;

    local procedure Initialize()
    var
        Shade: Record "VLS Shade";
        Host: Record "VLS Host";
        Pair: Record "VLS Pair";
        Tree: Record "VLS Tree";
    begin
        Shade.DeleteAll();
        Host.DeleteAll();
        Pair.DeleteAll();
        Tree.DeleteAll();
        AddShade('AQUA', 'Xray', false);
        AddShade('BLUE', 'Zulu', false);
        AddShade('GREEN', 'Mike', true);
        AddShade('RED', 'Alpha', false);
        AddShade('TAN', 'Bravo', false);
        Host."No." := 'H1';
        Host.Insert();
        AddPair('G1', 'A');
        AddPair('G2', 'B');
        AddTree('A', 0);
        AddTree('B', 0);
        AddTree('B1', 1);
        AddTree('C', 0);
        Clear(Observer);
        Seen := '';
        Handled := '';
    end;

    local procedure AddShade(NewCode: Code[10]; NewName: Text[30]; NewBlocked: Boolean)
    var
        Shade: Record "VLS Shade";
    begin
        Shade."Code" := NewCode;
        Shade.Name := NewName;
        Shade.Blocked := NewBlocked;
        Shade.Insert();
    end;

    local procedure AddPair(NewGroup: Code[10]; NewCode: Code[10])
    var
        Pair: Record "VLS Pair";
    begin
        Pair."Group" := NewGroup;
        Pair."Code" := NewCode;
        Pair.Insert();
    end;

    local procedure AddTree(NewCode: Code[10]; NewIndent: Integer)
    var
        Tree: Record "VLS Tree";
    begin
        Tree."Code" := NewCode;
        Tree.Indent := NewIndent;
        Tree.Insert();
    end;

    local procedure Block(BlockedCode: Code[10])
    var
        Shade: Record "VLS Shade";
    begin
        Shade.Get(BlockedCode);
        Shade.Blocked := true;
        Shade.Modify();
    end;

    local procedure NoHost()
    var
        Host: Record "VLS Host";
    begin
        Host.DeleteAll();
    end;

    // CLAIM: Which row the lookup list opens on when its OnOpenPage filters and the held value is a shown row.
    [Test]
    [HandlerFunctions('StayFiltered')]
    procedure TestField_Lookup_FilteredListHeldShown_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.FilterRel.SetValue('RED');
        ClearLastError();
        Commit();
        if Try_FilteredListHeldShown_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.FilterRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_FilteredListHeldShown_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_FilteredListHeldShown_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.FilterRel.Lookup();
    end;

    // CLAIM: Which row the lookup list opens on when its OnOpenPage filters out the held value, with shown rows on both sides.
    [Test]
    [HandlerFunctions('StayFiltered')]
    procedure TestField_Lookup_FilteredListHeldHidden_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.FilterRel.SetValue('GREEN');
        ClearLastError();
        Commit();
        if Try_FilteredListHeldHidden_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.FilterRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_FilteredListHeldHidden_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_FilteredListHeldHidden_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.FilterRel.Lookup();
    end;

    // CLAIM: Which row the lookup list opens on when its OnOpenPage filters out the held value, which sorts after every shown row.
    [Test]
    [HandlerFunctions('StayFiltered')]
    procedure TestField_Lookup_FilteredListHeldAfterLast_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Block('TAN');
        P.OpenEdit();
        P.FilterRel.SetValue('TAN');
        ClearLastError();
        Commit();
        if Try_FilteredListHeldAfterLast_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.FilterRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_FilteredListHeldAfterLast_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_FilteredListHeldAfterLast_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.FilterRel.Lookup();
    end;

    // CLAIM: Which row the lookup list opens on when its OnOpenPage sets another key and the variable is blank.
    [Test]
    [HandlerFunctions('StayKeyed')]
    procedure TestField_Lookup_KeyedListBlank_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_KeyedListBlank_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.KeyRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_KeyedListBlank_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_KeyedListBlank_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.KeyRel.Lookup();
    end;

    // CLAIM: Which row the lookup list opens on when its OnOpenPage sets another key and the variable holds a value.
    [Test]
    [HandlerFunctions('StayKeyed')]
    procedure TestField_Lookup_KeyedListHeld_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.KeyRel.SetValue('GREEN');
        ClearLastError();
        Commit();
        if Try_KeyedListHeld_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.KeyRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_KeyedListHeld_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_KeyedListHeld_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.KeyRel.Lookup();
    end;

    // CLAIM: Which row the lookup list opens on when its OnOpenPage finds the last row and the variable is blank.
    [Test]
    [HandlerFunctions('StayLasted')]
    procedure TestField_Lookup_LastedListBlank_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_LastedListBlank_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.LastRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_LastedListBlank_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LastedListBlank_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.LastRel.Lookup();
    end;

    // CLAIM: Which row the lookup list opens on when its OnOpenPage finds the last row and the variable holds a value.
    [Test]
    [HandlerFunctions('StayLasted')]
    procedure TestField_Lookup_LastedListHeld_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.LastRel.SetValue('GREEN');
        ClearLastError();
        Commit();
        if Try_LastedListHeld_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.LastRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_LastedListHeld_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LastedListHeld_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.LastRel.Lookup();
    end;

    // CLAIM: A Card that switches itself not editable in OnOpenPage still takes the picked row.
    [Test]
    [HandlerFunctions('Stay')]
    procedure TestField_Lookup_CardEditableOffInOpen_WritesRow()
    var
        P: TestPage "VLS Locked Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_CardEditableOffInOpen_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Plain.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_CardEditableOffInOpen_WritesRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_CardEditableOffInOpen_WritesRow(var P: TestPage "VLS Locked Card")
    begin
        P.Plain.Lookup();
    end;

    // CLAIM: A StandardDialog that switches itself not editable in OnOpenPage still takes the picked row.
    [Test]
    [HandlerFunctions('Stay')]
    procedure TestField_Lookup_DialogEditableOffInOpen_WritesRow()
    var
        P: TestPage "VLS Locked Dialog";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_DialogEditableOffInOpen_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Plain.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_DialogEditableOffInOpen_WritesRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_DialogEditableOffInOpen_WritesRow(var P: TestPage "VLS Locked Dialog")
    begin
        P.Plain.Lookup();
    end;

    // CLAIM: A Worksheet that switches itself not editable in OnOpenPage still takes the picked row.
    [Test]
    [HandlerFunctions('Stay')]
    procedure TestField_Lookup_SheetEditableOffInOpen_WritesRow()
    var
        P: TestPage "VLS Locked Sheet";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_SheetEditableOffInOpen_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Plain.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_SheetEditableOffInOpen_WritesRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_SheetEditableOffInOpen_WritesRow(var P: TestPage "VLS Locked Sheet")
    begin
        P.Plain.Lookup();
    end;

    // CLAIM: A Card whose source table has no row takes the picked row.
    [Test]
    [HandlerFunctions('Stay')]
    procedure TestField_Lookup_SourceCardNoRow_WritesRow()
    var
        P: TestPage "VLS Source Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        NoHost();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_SourceCardNoRow_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Plain.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_SourceCardNoRow_WritesRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_SourceCardNoRow_WritesRow(var P: TestPage "VLS Source Card")
    begin
        P.Plain.Lookup();
    end;

    // CLAIM: A Card with a ListPart takes the picked row.
    [Test]
    [HandlerFunctions('Stay')]
    procedure TestField_Lookup_CardWithListPart_WritesRow()
    var
        P: TestPage "VLS Part Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_CardWithListPart_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Plain.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_CardWithListPart_WritesRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_CardWithListPart_WritesRow(var P: TestPage "VLS Part Card")
    begin
        P.Plain.Lookup();
    end;

    // CLAIM: A relation to the first field of a two-field key writes that field.
    [Test]
    [HandlerFunctions('StayPair')]
    procedure TestField_Lookup_FirstKeyFieldRelation_WritesThatField()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_FirstKeyFieldRelation_WritesThatField(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.GroupRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_FirstKeyFieldRelation_WritesThatField', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_FirstKeyFieldRelation_WritesThatField(var P: TestPage "VLS Card")
    begin
        P.GroupRel.Lookup();
    end;

    // CLAIM: A handler that ends with OK() without Invoke on a list with rows writes a row.
    [Test]
    [HandlerFunctions('LoneOk')]
    procedure TestField_Lookup_LoneOk_WritesRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_LoneOk_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.Plain.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_LoneOk_WritesRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_LoneOk_WritesRow(var P: TestPage "VLS Card")
    begin
        P.Plain.Lookup();
    end;

    // CLAIM: The rows First and Next reach on a collapsed tree list.
    [Test]
    [HandlerFunctions('WalkTree')]
    procedure TestField_Lookup_TreeBlankWalk_ReachesRows()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_TreeBlankWalk_ReachesRows(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.TreeRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_TreeBlankWalk_ReachesRows', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_TreeBlankWalk_ReachesRows(var P: TestPage "VLS Card")
    begin
        P.TreeRel.Lookup();
    end;

    // CLAIM: Which row a collapsed tree list opens on when the variable holds a top row.
    [Test]
    [HandlerFunctions('StayTree')]
    procedure TestField_Lookup_TreeHeldTop_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.TreeRel.SetValue('B');
        ClearLastError();
        Commit();
        if Try_TreeHeldTop_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.TreeRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_TreeHeldTop_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_TreeHeldTop_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.TreeRel.Lookup();
    end;

    // CLAIM: Which row a collapsed tree list opens on when the variable holds a child row.
    [Test]
    [HandlerFunctions('StayTree')]
    procedure TestField_Lookup_TreeHeldChild_OpensOnRow()
    var
        P: TestPage "VLS Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.TreeRel.SetValue('B1');
        ClearLastError();
        Commit();
        if Try_TreeHeldChild_OpensOnRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.TreeRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_TreeHeldChild_OpensOnRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_TreeHeldChild_OpensOnRow(var P: TestPage "VLS Card")
    begin
        P.TreeRel.Lookup();
    end;

    // CLAIM: A blank Text variable on a Card with a source table takes the picked key.
    [Test]
    [HandlerFunctions('Stay')]
    procedure TestField_Lookup_TextOnSourceCard_WritesRow()
    var
        P: TestPage "VLS Source Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_TextOnSourceCard_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.TextRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_TextOnSourceCard_WritesRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_TextOnSourceCard_WritesRow(var P: TestPage "VLS Source Card")
    begin
        P.TextRel.Lookup();
    end;

    // CLAIM: A blank Text variable on a Worksheet takes the picked key.
    [Test]
    [HandlerFunctions('Stay')]
    procedure TestField_Lookup_TextOnWorksheet_WritesRow()
    var
        P: TestPage "VLS Sheet";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        P.OpenEdit();
        ClearLastError();
        Commit();
        if Try_TextOnWorksheet_WritesRow(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorText();
        Value := P.TextRel.Value();
        P.Close();
        Observer.Observe('TestField_Lookup_TextOnWorksheet_WritesRow', 'outcome=' + Outcome + ' value=' + Value + ' ' + Seen);
        Observer.Finish();
    end;

    [TryFunction]
    local procedure Try_TextOnWorksheet_WritesRow(var P: TestPage "VLS Sheet")
    begin
        P.TextRel.Lookup();
    end;

    // CLAIM: A StandardDialog run by code into a PageHandler takes the picked row.
    [Test]
    [HandlerFunctions('RunDialog,Stay')]
    procedure TestField_Lookup_DialogRunByCode_WritesRow()
    begin
        Initialize();
        Commit();
        Page.Run(Page::"VLS Dialog");
        Observer.Observe('TestField_Lookup_DialogRunByCode_WritesRow', Handled + ' ' + Seen);
        Observer.Finish();
    end;

    [PageHandler]
    procedure RunDialog(var P: TestPage "VLS Dialog")
    begin
        ClearLastError();
        if Try_DialogRunByCode_WritesRow(P) then
            Handled := 'outcome=ok'
        else
            Handled := 'outcome=' + GetLastErrorText();
        Handled += ' value=' + P.Plain.Value();
    end;

    [TryFunction]
    local procedure Try_DialogRunByCode_WritesRow(var P: TestPage "VLS Dialog")
    begin
        P.Plain.Lookup();
    end;

    // CLAIM: A Worksheet run by code into a PageHandler takes the picked row.
    [Test]
    [HandlerFunctions('RunSheet,Stay')]
    procedure TestField_Lookup_SheetRunByCode_WritesRow()
    begin
        Initialize();
        Commit();
        Page.Run(Page::"VLS Sheet");
        Observer.Observe('TestField_Lookup_SheetRunByCode_WritesRow', Handled + ' ' + Seen);
        Observer.Finish();
    end;

    [PageHandler]
    procedure RunSheet(var P: TestPage "VLS Sheet")
    begin
        ClearLastError();
        if Try_SheetRunByCode_WritesRow(P) then
            Handled := 'outcome=ok'
        else
            Handled := 'outcome=' + GetLastErrorText();
        Handled += ' value=' + P.Plain.Value();
    end;

    [TryFunction]
    local procedure Try_SheetRunByCode_WritesRow(var P: TestPage "VLS Sheet")
    begin
        P.Plain.Lookup();
    end;

    [ModalPageHandler]
    procedure StayFiltered(var L: TestPage "VLS Filtered")
    begin
        Seen += 'at=' + L."Code".Value();
    end;

    [ModalPageHandler]
    procedure StayKeyed(var L: TestPage "VLS Keyed")
    begin
        Seen += 'at=' + L."Code".Value();
    end;

    [ModalPageHandler]
    procedure StayLasted(var L: TestPage "VLS Lasted")
    begin
        Seen += 'at=' + L."Code".Value();
    end;

    [ModalPageHandler]
    procedure Stay(var L: TestPage "VLS Shades")
    begin
        Seen += 'at=' + L."Code".Value();
    end;

    [ModalPageHandler]
    procedure StayPair(var L: TestPage "VLS Pairs")
    begin
        Seen += 'at=' + L."Group".Value();
        L.Next();
    end;

    [ModalPageHandler]
    procedure LoneOk(var L: TestPage "VLS Shades")
    begin
        L.First();
        L.Next();
        L.OK();
    end;

    [ModalPageHandler]
    procedure WalkTree(var L: TestPage "VLS Trees")
    begin
        Seen += 'at=' + L."Code".Value() + ' rows=';
        if L.First() then
            repeat
                Seen += L."Code".Value() + ',';
            until not L.Next();
    end;

    [ModalPageHandler]
    procedure StayTree(var L: TestPage "VLS Trees")
    begin
        Seen += 'at=' + L."Code".Value();
    end;
}
