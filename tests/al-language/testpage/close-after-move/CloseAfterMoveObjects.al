// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-close-method
// Scope: in-scope
// Fixtures of "TPG CAM Tests" (al-runner 11249): list pages whose action calls CurrPage.Close(), most of them after leaving
// another row in Rec. Every list page has the same actions; the pages differ in type, Editable, read triggers,
// close triggers and SourceTableTemporary; Temp fills its source in OnOpenPage, Filtered sets a filter and a sort key there.
// "TPG CAM Other" is the page an action runs before Close.
// local object: the pages' own trigger sets are under test, and the test commits.

table 65251 "TPG CAM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByName; Name) { }
    }
}

page 65260 "TPG CAM NoRead"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
}

page 65261 "TPG CAM NoReadCl"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        exit(Log.Answer('Close'));
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65262 "TPG CAM Agr"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;
}

page 65263 "TPG CAM AgrCl"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        exit(Log.Answer('Close'));
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65264 "TPG CAM Agcr"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65265 "TPG CAM AgcrCl"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        exit(Log.Answer('Close'));
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65266 "TPG CAM Both"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65267 "TPG CAM BothCl"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        exit(Log.Answer('Close'));
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65268 "TPG CAM Edit"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;
}

page 65269 "TPG CAM EditCl"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        exit(Log.Answer('Close'));
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65270 "TPG CAM Sheet"
{
    PageType = Worksheet;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;
}

page 65271 "TPG CAM SheetCl"
{
    PageType = Worksheet;
    SourceTable = "TPG CAM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        exit(Log.Answer('Close'));
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65272 "TPG CAM AgrQ"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        exit(Log.Answer('Close'));
    end;
}

page 65273 "TPG CAM AgrX"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65274 "TPG CAM Temp"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    var
        Row: Record "TPG CAM Row";
    begin
        if Row.FindSet() then
            repeat
                Rec := Row;
                Rec.Insert();
            until Row.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;
}

page 65275 "TPG CAM Filtered"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WalkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(LastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UnstoredClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z';
                    Rec.Name := 'z';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'changed';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Name := 'modified';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(DeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    Rec.Next();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(UpdateClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Update(false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(VetoClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(MsgClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Message('%1 rows', Walked);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(OtherPageClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Walked: Integer;
                begin
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    Page.RunModal(Page::"TPG CAM Other");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(FilterOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter("No.", '<>B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ResetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey(Name);
                    Rec.Ascending(false);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('K(' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MarkClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('MK(' + Format(Rec.MarkedOnly()) + ' ' + Format(Rec.Mark()) + ')');
                    Rec.MarkedOnly(false);
                    Rec.Get('C');
                    Log.Add('MC(' + Format(Rec.Mark()) + ')');
                end;
            }
            action(ModifyShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(ModifyShownMovedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'mod';
                    Rec.Modify();
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                end;
            }
            action(GroupClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("No.", '<>B');
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ')');
                    Log.Add('G(' + Format(Rec.FilterGroup()) + ' ' + Rec.GetFilters() + ')');
                    Rec.FilterGroup(2);
                    Log.Add('G2(' + Rec.GetFilters() + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnOpenPage()
    begin
        Rec.SetFilter(Name, '<>z');
        Rec.SetCurrentKey(Name);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;
}

page 65276 "TPG CAM Other"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
}
