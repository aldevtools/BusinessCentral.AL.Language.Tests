// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Fixtures: the pages of the sales-prices-shape probe, one property each (see the test codeunits). Page ids 64104 and up.
// local object: each page sets its own page properties and triggers, which are what the tests measure.

// P00: control: the plain page (header group, DelayedInsert, only OnAfterGetCurrRecord).
page 64104 "LT SP P00"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P01: OnInit sets page variables.
page 64105 "LT SP P01"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];
        Flag: Boolean;
        Counter: Integer;

    trigger OnInit()
    begin
        Flag := true;
        Counter := 5;
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P02: OnInit reads CurrPage.LookupMode.
page 64106 "LT SP P02"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];
        IsLookup: Boolean;

    trigger OnInit()
    begin
        IsLookup := CurrPage.LookupMode;
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P03: OnOpenPage declared with an empty body.
page 64107 "LT SP P03"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnOpenPage()
    begin
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P04: OnOpenPage sets a filter and calls CurrPage.Update(false).
page 64108 "LT SP P04"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnOpenPage()
    begin
        Rec.SetFilter("No.", 'A..F');
        CurrPage.Update(false);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P05: OnOpenPage sets a filter, no Update.
page 64109 "LT SP P05"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnOpenPage()
    begin
        Rec.SetFilter("No.", 'A..F');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P06: OnOpenPage calls only CurrPage.Update(false).
page 64110 "LT SP P06"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnOpenPage()
    begin
        CurrPage.Update(false);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P07: Editable expression over a variable that OnAfterGetCurrRecord sets.
page 64111 "LT SP P07"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                    Editable = GroupEditable;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];
        GroupEditable: Boolean;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
        GroupEditable := Rec."Group Code" <> 'G2';
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P08: Visible expression over a variable on the header group.
page 64112 "LT SP P08"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                Visible = not HideFilters;
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];
        HideFilters: Boolean;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P08b: Visible expression over a variable on a repeater field.
page 64113 "LT SP P08b"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                    Visible = not HideGroup;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];
        HideGroup: Boolean;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P09: static Visible = false on a repeater field.
page 64114 "LT SP P09"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P10: SaveValues = true.
page 64115 "LT SP P10"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;
    SaveValues = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P11: DelayedInsert = false.
page 64116 "LT SP P11"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P12: DataCaptionExpression over a variable that the field trigger sets.
page 64117 "LT SP P12"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;
    DataCaptionExpression = PageCaptionText;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];
        PageCaptionText: Text;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        PageCaptionText := 'F' + NewFilter;
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P13: OnOpenPage: CurrPage.Editable(false).
page 64118 "LT SP P13"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P14: OnOpenPage: CurrPage.Editable(true).
page 64119 "LT SP P14"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnOpenPage()
    begin
        CurrPage.Editable(true);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P15: OnValidate before SaveRecord: CurrPage.Editable(false).
page 64120 "LT SP P15"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.Editable(false);
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P16: OnValidate between SaveRecord and the Update: CurrPage.Editable(false).
page 64121 "LT SP P16"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        CurrPage.Editable(false);
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P17: OnValidate after the Update, before the After filter: CurrPage.Editable(false).
page 64122 "LT SP P17"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        CurrPage.Editable(false);
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P17b: OnValidate at the end, after the After filter: CurrPage.Editable(false).
page 64123 "LT SP P17b"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        CurrPage.Editable(false);
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P18: OnValidate between SaveRecord and the Update: CurrPage.Editable(true).
page 64124 "LT SP P18"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        CurrPage.Editable(true);
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P19: OnAfterGetCurrRecord: CurrPage.Editable(false).
page 64125 "LT SP P19"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
        CurrPage.Editable(false);
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P20: OnAfterGetCurrRecord: CurrPage.Editable(true).
page 64126 "LT SP P20"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
        CurrPage.Editable(true);
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P21: OnOpenPage: CurrPage.LookupMode := true.
page 64127 "LT SP P21"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode := true;
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P22: OnValidate between SaveRecord and the Update: CurrPage.LookupMode := true.
page 64128 "LT SP P22"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        CurrPage.LookupMode := true;
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P23: OnValidate between SaveRecord and the Update: CurrPage.Caption := 'x'.
page 64129 "LT SP P23"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        CurrPage.Caption := 'x';
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P25: OnValidate before the Update: CurrPage.SetTableView(a record with a No. filter).
page 64130 "LT SP P25"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
        Other: Record "LT RZ Line";
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        Other.SetRange("No.", 'A', 'E');
        CurrPage.SetTableView(Other);
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

// P26: OnValidate after the Update: CurrPage.SetTableView(a record with a No. filter).
page 64131 "LT SP P26"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBeforeG0; FilterBeforeG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG0, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfterG0; FilterAfterG0)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG0, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
        G0: Text;
        G2: Text;
        Other: Record "LT RZ Line";
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        Other.SetRange("No.", 'A', 'E');
        CurrPage.SetTableView(Other);
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        Rec.FilterGroup(2);
        G2 := Rec.GetFilter("Group Code");
        Rec.FilterGroup(0);
        G0 := Rec.GetFilter("Group Code");
        Log.Add('A:f ' + G0 + '|' + G2);
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;
}

