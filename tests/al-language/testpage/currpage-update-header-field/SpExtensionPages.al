// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Fixtures of the sales-prices-shape probe: base pages (64140 - 64148), see SpExtensionTests.al.
// local object: the triggers, events and properties of these base pages are what the tests measure.

// E1 base: a List with the repeater only and OnAfterGetCurrRecord (the page the extension E1 extends).
page 64140 "LT SP E1 Base"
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
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// E2 base: a List with the repeater only and OnAfterGetCurrRecord (the page the extension E2 extends).
page 64141 "LT SP E2 Base"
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
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// E3 base: a List with the repeater only and OnAfterGetCurrRecord (the page the extension E3 extends).
page 64142 "LT SP E3 Base"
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
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// E4 base: a List with the repeater only and OnAfterGetCurrRecord (the page the extension E4 extends).
page 64143 "LT SP E4 Base"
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
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// E5 base: a List with the repeater only and OnAfterGetCurrRecord (the page the extension E5 extends).
page 64144 "LT SP E5 Base"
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
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// E6 Base: a List with the four header fields (the base page of the extension E6, which only adds OnAfterValidate to the fields).
page 64146 "LT SP E6 Base"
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

// FA: every property of the Sales Prices page that could matter: SaveValues, DelayedInsert, DataCaptionExpression, a header group with a Visible
// expression and a second one with an Editable = false field that has an OnAssistEdit, Editable expressions on repeater fields, a field with Visible = false, system
// part factboxes, actions with Visible expressions and CurrPage.Update, a promoted area, OnInit (variables, CurrPage.LookupMode), OnOpenPage (an event, filters,
// CurrPage.Update(false), a caption), OnAfterGetCurrRecord (an Editable variable and an event).
page 64148 "LT SP FA"
{
    Caption = 'LT SP Full';
    DataCaptionExpression = PageCaptionText;
    DelayedInsert = true;
    PageType = List;
    SaveValues = true;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                Visible = not IsOnMobile;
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
            group(FiltersMobile)
            {
                Caption = 'Filters';
                Visible = IsOnMobile;
                field(FilterDescription; GetFilterDescription())
                {
                    ApplicationArea = All;
                    Editable = false;
                    ShowCaption = false;

                    trigger OnAssistEdit()
                    begin
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Control1)
            {
                ShowCaption = false;
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    Editable = TypeEditable;
                }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                    Editable = CodeEditable;

                    trigger OnValidate()
                    begin
                        CodeEditable := Rec."Group Code" <> 'G2';
                    end;
                }
                field(SystemId; Rec.SystemId)
                {
                    ApplicationArea = All;
                    Visible = false;
                }
            }
        }
        area(Factboxes)
        {
            systempart(Control1900383207; Links)
            {
                ApplicationArea = RecordLinks;
                Visible = false;
            }
            systempart(Control1905767507; Notes)
            {
                ApplicationArea = Notes;
                Visible = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FilterAct)
            {
                ApplicationArea = All;
                Caption = 'Filter';
                Visible = IsOnMobile;

                trigger OnAction()
                begin
                    SetEditableFields();
                end;
            }
            action(ClearFilterAct)
            {
                ApplicationArea = All;
                Caption = 'Clear Filter';
                Visible = IsOnMobile;

                trigger OnAction()
                begin
                    Rec.Reset();
                    SetEditableFields();
                end;
            }
            action(CopyAct)
            {
                ApplicationArea = All;
                Caption = 'Copy';
                Visible = not IsLookupMode;

                trigger OnAction()
                begin
                    CurrPage.Update();
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(FilterAct_Promoted; FilterAct)
                {
                }
                actionref(ClearFilterAct_Promoted; ClearFilterAct)
                {
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
        CodeEditable := Rec."Group Code" <> 'G2';
        OnAfterGetCurrRecordOnAfterCalc(Rec, CodeEditable);
    end;

    trigger OnInit()
    begin
        FilterEnable := true;
        CodeEditable := true;
        IsLookupMode := CurrPage.LookupMode;
    end;

    trigger OnOpenPage()
    var
        IsHandled: Boolean;
    begin
        IsOnMobile := ClientTypeManagement.GetCurrentClientType() = CLIENTTYPE::Phone;

        IsHandled := false;
        OnOpenPageOnBeforeGetRecFilters(Rec, IsHandled);
        if IsHandled then
            exit;
        GetRecFilters();
        SetRecFilters();
        SetCaption();
    end;

    var
        FilterBeforeG0: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfterG0: Code[20];
        FilterAfterG2: Code[20];
        ClientTypeManagement: Codeunit "Client Type Management";
        PageCaptionText: Text;
        CodeFilter: Text;
        IsOnMobile: Boolean;
        IsLookupMode: Boolean;
        TypeEditable: Boolean;
        CodeEditable: Boolean;
        FilterEnable: Boolean;

    local procedure GetRecFilters()
    begin
        if Rec.GetFilters() <> '' then
            CodeFilter := Rec.GetFilter("No.");
    end;

    local procedure SetRecFilters()
    begin
        FilterEnable := true;
        if CodeFilter <> '' then
            Rec.SetFilter("No.", CodeFilter)
        else
            Rec.SetRange("No.");
        SetEditableFields();
        CurrPage.Update(false);
    end;

    local procedure SetCaption()
    begin
        if IsOnMobile then
            PageCaptionText := ''
        else
            PageCaptionText := GetFilterDescription();
    end;

    local procedure GetFilterDescription(): Text
    begin
        GetRecFilters();
        exit(StrSubstNo('%1 %2', Rec.TableCaption(), CodeFilter));
    end;

    local procedure SetEditableFields()
    begin
        TypeEditable := Rec.GetFilter("No.") = '';
        CodeEditable := CodeEditable and (Rec.GetFilter("Group Code") = '');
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

    [IntegrationEvent(false, false)]
    local procedure OnAfterGetCurrRecordOnAfterCalc(var Line: Record "LT RZ Line"; var NewCodeEditable: Boolean)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnOpenPageOnBeforeGetRecFilters(var Line: Record "LT RZ Line"; var IsHandled: Boolean)
    begin
    end;
}

// Base: every property of the Sales Prices page that could matter: SaveValues, DelayedInsert, DataCaptionExpression, a header group with a Visible
// expression and a second one with an Editable = false field that has an OnAssistEdit, Editable expressions on repeater fields, a field with Visible = false, system
// part factboxes, actions with Visible expressions and CurrPage.Update, a promoted area, OnInit (variables, CurrPage.LookupMode), OnOpenPage (an event, filters,
// CurrPage.Update(false), a caption), OnAfterGetCurrRecord (an Editable variable and an event); the four header fields come from a page extension.
page 64145 "LT SP FE Base"
{
    Caption = 'LT SP Full';
    DataCaptionExpression = PageCaptionText;
    DelayedInsert = true;
    PageType = List;
    SaveValues = true;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                Visible = not IsOnMobile;
            }
            group(FiltersMobile)
            {
                Caption = 'Filters';
                Visible = IsOnMobile;
                field(FilterDescription; GetFilterDescription())
                {
                    ApplicationArea = All;
                    Editable = false;
                    ShowCaption = false;

                    trigger OnAssistEdit()
                    begin
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Control1)
            {
                ShowCaption = false;
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    Editable = TypeEditable;
                }
                field("Group Code"; Rec."Group Code")
                {
                    ApplicationArea = All;
                    Editable = CodeEditable;

                    trigger OnValidate()
                    begin
                        CodeEditable := Rec."Group Code" <> 'G2';
                    end;
                }
                field(SystemId; Rec.SystemId)
                {
                    ApplicationArea = All;
                    Visible = false;
                }
            }
        }
        area(Factboxes)
        {
            systempart(Control1900383207; Links)
            {
                ApplicationArea = RecordLinks;
                Visible = false;
            }
            systempart(Control1905767507; Notes)
            {
                ApplicationArea = Notes;
                Visible = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FilterAct)
            {
                ApplicationArea = All;
                Caption = 'Filter';
                Visible = IsOnMobile;

                trigger OnAction()
                begin
                    SetEditableFields();
                end;
            }
            action(ClearFilterAct)
            {
                ApplicationArea = All;
                Caption = 'Clear Filter';
                Visible = IsOnMobile;

                trigger OnAction()
                begin
                    Rec.Reset();
                    SetEditableFields();
                end;
            }
            action(CopyAct)
            {
                ApplicationArea = All;
                Caption = 'Copy';
                Visible = not IsLookupMode;

                trigger OnAction()
                begin
                    CurrPage.Update();
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(FilterAct_Promoted; FilterAct)
                {
                }
                actionref(ClearFilterAct_Promoted; ClearFilterAct)
                {
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
        CodeEditable := Rec."Group Code" <> 'G2';
        OnAfterGetCurrRecordOnAfterCalc(Rec, CodeEditable);
    end;

    trigger OnInit()
    begin
        FilterEnable := true;
        CodeEditable := true;
        IsLookupMode := CurrPage.LookupMode;
    end;

    trigger OnOpenPage()
    var
        IsHandled: Boolean;
    begin
        IsOnMobile := ClientTypeManagement.GetCurrentClientType() = CLIENTTYPE::Phone;

        IsHandled := false;
        OnOpenPageOnBeforeGetRecFilters(Rec, IsHandled);
        if IsHandled then
            exit;
        GetRecFilters();
        SetRecFilters();
        SetCaption();
    end;

    var
        ClientTypeManagement: Codeunit "Client Type Management";
        PageCaptionText: Text;
        CodeFilter: Text;
        IsOnMobile: Boolean;
        IsLookupMode: Boolean;
        TypeEditable: Boolean;
        CodeEditable: Boolean;
        FilterEnable: Boolean;

    local procedure GetRecFilters()
    begin
        if Rec.GetFilters() <> '' then
            CodeFilter := Rec.GetFilter("No.");
    end;

    local procedure SetRecFilters()
    begin
        FilterEnable := true;
        if CodeFilter <> '' then
            Rec.SetFilter("No.", CodeFilter)
        else
            Rec.SetRange("No.");
        SetEditableFields();
        CurrPage.Update(false);
    end;

    local procedure SetCaption()
    begin
        if IsOnMobile then
            PageCaptionText := ''
        else
            PageCaptionText := GetFilterDescription();
    end;

    local procedure GetFilterDescription(): Text
    begin
        GetRecFilters();
        exit(StrSubstNo('%1 %2', Rec.TableCaption(), CodeFilter));
    end;

    local procedure SetEditableFields()
    begin
        TypeEditable := Rec.GetFilter("No.") = '';
        CodeEditable := CodeEditable and (Rec.GetFilter("Group Code") = '');
    end;


    [IntegrationEvent(false, false)]
    local procedure OnAfterGetCurrRecordOnAfterCalc(var Line: Record "LT RZ Line"; var NewCodeEditable: Boolean)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnOpenPageOnBeforeGetRecFilters(var Line: Record "LT RZ Line"; var IsHandled: Boolean)
    begin
    end;
}

// S1: a plain page with subscribers to its OnOpenPage and OnAfterGetCurrRecord events (codeunit 64160).
page 64147 "LT SP S1"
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

// Subscribers to the page triggers of page 64147 "LT SP S1" (a plain page): they log S:open and S:<key>.
codeunit 64160 "LT SP Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"LT SP S1", 'OnOpenPageEvent', '', false, false)]
    local procedure OnOpenS1(var Rec: Record "LT RZ Line")
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('S:open');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SP S1", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnCurrS1(var Rec: Record "LT RZ Line")
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('S:' + Rec."No.");
    end;
}
