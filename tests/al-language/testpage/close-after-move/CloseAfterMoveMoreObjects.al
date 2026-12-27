// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-close-method
// Scope: in-scope
// Fixtures of "TPG CAM More Tests" (al-runner 11249): what the action does after CurrPage.Close(), an error in
// OnQueryClosePage, a SourceTableView, a FlowField whose lines the action adds, and the sort and routes set by the test.
// local object: the pages' own trigger sets are under test, and the test commits.

table 65271 "TPG CAM Flow Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Lines; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("TPG CAM Flow Line" where("Parent No." = field("No.")));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 65272 "TPG CAM Flow Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Parent No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Parent No.", "Line No.") { Clustered = true; }
    }
}

page 65284 "TPG CAM MoreAgr"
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
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterLastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.FindLast();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MovedAfterLastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.FindLast();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterNextClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Next();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterGetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Get('C');
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Name := 'after';
                    Rec.Modify();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterDeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Delete();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterFilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterErrorClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Error('after close');
                end;
            }
            action(ClearedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Clear(Rec);
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(NewKeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec."No." := 'Z';
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(DeleteShownClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Delete();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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

page 65285 "TPG CAM MoreBothCl"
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
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterLastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.FindLast();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MovedAfterLastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.FindLast();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterNextClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Next();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterGetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Get('C');
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Name := 'after';
                    Rec.Modify();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterDeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Delete();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterFilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterErrorClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Error('after close');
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
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65286 "TPG CAM MoreNoRead"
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
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterLastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.FindLast();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(MovedAfterLastClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('B');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.FindLast();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterNextClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Next();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterGetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Get('C');
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterModifyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Name := 'after';
                    Rec.Modify();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterDeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Delete();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterFilterClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.SetFilter("No.", '<>A');
                    Rec.FindFirst();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(AfterErrorClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Error('after close');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
}

page 65287 "TPG CAM MoreErr"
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
                    Log.SetAnswer('Close', false);
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
        if not Log.Answer('Close') then
            Error('query close');
        exit(true);
    end;
}

page 65288 "TPG CAM MoreErrNoRead"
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
                    Log.SetAnswer('Close', false);
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Log.Answer('Close') then
            Error('query close');
        exit(true);
    end;
}

page 65289 "TPG CAM MoreView"
{
    PageType = List;
    SourceTable = "TPG CAM Row";
    SourceTableView = sorting(Name) order(descending) where("No." = filter(<>'Q'));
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
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(GetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(SameChangedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Name := 'own';
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(KeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetCurrentKey("No.");
                    Rec.Ascending(true);
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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

page 65290 "TPG CAM MoreFlow"
{
    PageType = List;
    SourceTable = "TPG CAM Flow Row";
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
                field(LinesF; Rec.Lines) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    AddLine(Rec."No.");
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' n=' + Format(Rec.Lines) + ' xn=' + Format(xRec.Lines) + ')');
                end;
            }
            action(InsertGetClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    AddLine(Rec."No.");
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' n=' + Format(Rec.Lines) + ' xn=' + Format(xRec.Lines) + ')');
                end;
            }
            action(InsertCalcClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    AddLine(Rec."No.");
                    Rec.CalcFields(Lines);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' n=' + Format(Rec.Lines) + ' xn=' + Format(xRec.Lines) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ' n=' + Format(Rec.Lines) + ')');
    end;

    local procedure AddLine(ParentNo: Code[10])
    var
        Line: Record "TPG CAM Flow Line";
    begin
        Line."Parent No." := ParentNo;
        Line."Line No." := Line.Count() + 1;
        Line.Insert();
    end;
}

page 65291 "TPG CAM EdErr"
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
                    Log.SetAnswer('Close', false);
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
        if not Log.Answer('Close') then
            Error('query close');
        exit(true);
    end;
}

page 65292 "TPG CAM WsErr"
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
                    Log.SetAnswer('Close', false);
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
        if not Log.Answer('Close') then
            Error('query close');
        exit(true);
    end;
}

page 65293 "TPG CAM TmpErr"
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
                    Log.SetAnswer('Close', false);
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Log.Answer('Close') then
            Error('query close');
        exit(true);
    end;
}

page 65294 "TPG CAM CurrErr"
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
                    Log.SetAnswer('Close', false);
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
        if not Log.Answer('Close') then
            Error('query close');
        exit(true);
    end;
}

page 65295 "TPG CAM CloseErr"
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
                    Log.SetAnswer('Close', false);
                    if Rec.FindSet() then
                        repeat
                            Walked += 1;
                        until Rec.Next() = 0;
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.SetAnswer('Close', false);
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
        if not Log.Answer('Close') then
            Error('query close');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ')');
    end;
}

page 65296 "TPG CAM OnceTrue"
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
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(true);
    end;
}

page 65297 "TPG CAM OnceFalse"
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
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(CloseOnlyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Raised: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' a=' + Format(CloseAction) + ')');
        if not Raised then begin
            Raised := true;
            Error('query close');
        end;
        exit(false);
    end;
}

page 65298 "TPG CAM EdAfter"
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
            action(AfterDeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Delete();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(ClearedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Clear(Rec);
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(NewKeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec."No." := 'Z';
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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

page 65299 "TPG CAM WsAfter"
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
            action(AfterDeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Delete();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(ClearedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Clear(Rec);
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(NewKeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec."No." := 'Z';
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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

page 65300 "TPG CAM TmpAfter"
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
            action(AfterDeleteClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get('C');
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec.Delete();
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(ClearedClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Clear(Rec);
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                end;
            }
            action(NewKeyClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                    Log.Add('E(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
                    Rec."No." := 'Z';
                    Log.Add('F(' + Rec."No." + '.' + Rec.Name + ' x=' + xRec."No." + '.' + xRec.Name + ' f=' + Rec.GetFilters() + ' k=' + Rec.CurrentKey() + ' ' + Format(Rec.Ascending()) + ')');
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
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R(' + Rec."No." + '.' + Rec.Name + ')');
    end;
}
