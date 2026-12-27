// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Fixtures of the sales-prices-shape probe: page extensions of the base pages of SpExtensionPages.al (64150 - 64156).
// local object: the page extensions and their triggers are what the tests measure.

// E1: a page extension that only adds the four header fields (no trigger).
pageextension 64150 "LT SP E1" extends "LT SP E1 Base"
{
    layout
    {
        addfirst(Content)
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
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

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

// E2: the extension adds OnOpenPage (logs X:open).
pageextension 64151 "LT SP E2" extends "LT SP E2 Base"
{
    layout
    {
        addfirst(Content)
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
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnOpenPage()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('X:open');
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

// E3: the extension adds OnAfterGetCurrRecord (logs X:<key>).
pageextension 64152 "LT SP E3" extends "LT SP E3 Base"
{
    layout
    {
        addfirst(Content)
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
        Log.Add('X:' + Rec."No.");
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

// E4: the extension adds OnAfterGetRecord (logs X:<key>).
pageextension 64153 "LT SP E4" extends "LT SP E4 Base"
{
    layout
    {
        addfirst(Content)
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
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('X:' + Rec."No.");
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

// E5: the extension adds OnOpenPage that sets a No. filter and calls CurrPage.Update(false).
pageextension 64154 "LT SP E5" extends "LT SP E5 Base"
{
    layout
    {
        addfirst(Content)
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

// E6: the extension adds OnAfterValidate to the four header fields of its base page (logs X:after).
pageextension 64156 "LT SP E6" extends "LT SP E6 Base"
{
    layout
    {
        modify(FilterBeforeG0)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "LT RZ Log Mgt";
            begin
                Log.Add('X:after');
            end;
        }
        modify(FilterBeforeG2)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "LT RZ Log Mgt";
            begin
                Log.Add('X:after');
            end;
        }
        modify(FilterAfterG0)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "LT RZ Log Mgt";
            begin
                Log.Add('X:after');
            end;
        }
        modify(FilterAfterG2)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "LT RZ Log Mgt";
            begin
                Log.Add('X:after');
            end;
        }
    }
}

// FE: the extension adds the four header fields to the all-together page FE Base.
pageextension 64155 "LT SP FE" extends "LT SP FE Base"
{
    layout
    {
        addfirst(Content)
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
        }
    }

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];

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

