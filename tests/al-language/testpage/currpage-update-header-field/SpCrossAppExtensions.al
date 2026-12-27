// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: pages 93972 and 93973 and the log of app A (tests/al-language-xapp-a/testpage/currpage-update-header-field/SpCrossAppFixtures.al)
// Page extensions in the main test app of two List pages of app A (X1: four header fields; X2: the same plus OnOpenPage and OnAfterGetCurrRecord).
// local object: page extensions in another app than their base page are what the tests measure.

// X1: a page extension in another app than its base page: the four header fields, no trigger.
pageextension 64157 "LT SP X1" extends "LT SP XA Base 1"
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
        Log: Codeunit "LT SP XA Log Mgt";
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

// X2: a page extension in another app than its base page: the four header fields, OnOpenPage and OnAfterGetCurrRecord.
pageextension 64158 "LT SP X2" extends "LT SP XA Base 2"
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
        Log: Codeunit "LT SP XA Log Mgt";
    begin
        Log.Add('X:open');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SP XA Log Mgt";
    begin
        Log.Add('X:' + Rec."No.");
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT SP XA Log Mgt";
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
