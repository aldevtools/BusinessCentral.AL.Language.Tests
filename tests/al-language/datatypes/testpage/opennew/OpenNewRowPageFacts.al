// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); tables 57201 to 57207 (OpenNewRowTables.al), pages 57240 to 57262, test codeunit
//   57292
// Probe: written as a standalone extension and run on a local BC on Linux (27.5, 28.5, 29.0, the CI setup of each leg); every
//   literal asserted below is what those tiers produced, the same on all three. The corpus CI matrix checks them again.
// Area: TestPage.OpenNew() on a NavigatePage over a temporary table whose OnOpenPage inserts the blank row (`Rec.Init();
//   Rec.Insert();`), the shape of OpenNewTempOnOpenPageRow.al NavTemp_OpenNew_SetValue_Close, with one fact changed per page
//   (review of al-runner PR 10327, page properties, controls and source tables): a group around the field; a footer Next action
//   whose OnAction changes a page variable (invoked or not); Back, Next and Finish footer actions with Enabled bound to page
//   variables (Next invoked or not); a control Caption, ToolTip or InstructionalText; a page Caption; a table Caption; a field
//   Caption; a field InitValue; DelayedInsert = true; InsertAllowed = false; ModifyAllowed = false; a Code key; a two-field
//   key; a table with Boolean, Decimal and Option fields; a wizard with all of Caption, UsageCategory, ApplicationArea, two
//   groups (one with InstructionalText), a field Caption and ToolTip, and the three footer actions. Page types of the same
//   shape: Document, List, ListPlus, StandardDialog, Worksheet.
// Observed: Editable(), the key and Label shown after the open, after the action and after SetValue, whether the action,
//   SetValue and Close raise (text and code).
// Result: every NavigatePage cell shows the inserted row (blank Label, or 'Init' from InitValue), SetValue succeeds and Close
//   succeeds, except ModifyAllowed = false: SetValue succeeds and Close fails with "Page cannot be saved." (TestWrapped).
//   InsertAllowed = false and DelayedInsert = true change nothing. The StandardDialog behaves like the NavigatePage. The
//   Document, List and ListPlus start a new row: Close fails with "The record in table PGOR Setting already exists. ..."
//   (TestWrapped). OpenNew of the Worksheet fails: "The view mode 'Create' is not supported by the page ID '57261'."
//   (NotSupportedPageViewMode).
// Not measured: a part on the page; a page extension or subscriber (OpenNewTempOnOpenPageRowProps.al); an action whose OnAction
//   writes Rec; Editable = false (OpenNewTempOnOpenPageRowProps.al); the trigger log of these pages.
// local object: the page properties, controls, actions, key types and page types are what the tests check
// BC versions: 27, 28, 29

page 57240 "PGOR Nav Base"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57241 "PGOR Nav Group"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(LabelCtl; Rec.Label) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57242 "PGOR Nav FooterNext"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NextAction)
            {
                ApplicationArea = All;
                Caption = 'Next';
                InFooterBar = true;

                trigger OnAction()
                begin
                    Step += 1;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;

    var
        Step: Integer;
}

page 57243 "PGOR Nav BackNextFinish"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(BackAction)
            {
                ApplicationArea = All;
                Caption = 'Back';
                Enabled = BackEnabled;
                InFooterBar = true;

                trigger OnAction()
                begin
                    Step -= 1;
                    BackEnabled := Step > 1;
                end;
            }
            action(NextAction)
            {
                ApplicationArea = All;
                Caption = 'Next';
                Enabled = NextEnabled;
                InFooterBar = true;

                trigger OnAction()
                begin
                    Step += 1;
                    BackEnabled := Step > 1;
                end;
            }
            action(FinishAction)
            {
                ApplicationArea = All;
                Caption = 'Finish';
                InFooterBar = true;

                trigger OnAction()
                begin
                    Step := 99;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Step := 1;
        NextEnabled := true;
    end;

    var
        Step: Integer;
        BackEnabled: Boolean;
        NextEnabled: Boolean;
}

page 57244 "PGOR Nav CtlCaption"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; Caption = 'Account Name'; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57245 "PGOR Nav CtlToolTip"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; ToolTip = 'Specifies the name.'; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57246 "PGOR Nav CtlInstr"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; InstructionalText = 'Type a name.'; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57247 "PGOR Nav TableCaption"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting Cap";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57248 "PGOR Nav InitValue"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting Init";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57249 "PGOR Nav FieldCaption"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting FieldCap";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57250 "PGOR Nav DelayedInsert"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57251 "PGOR Nav NoInsert"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57252 "PGOR Nav NoModify"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57253 "PGOR Nav Coded"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Coded";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.Code) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57254 "PGOR Nav Pair"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Pair";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.Line) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57255 "PGOR Nav Typed"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Typed";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
            field(ActiveCtl; Rec.Active) { ApplicationArea = All; }
            field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
            field(KindCtl; Rec.Kind) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57256 "PGOR Nav Wizard"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting Cap";
    SourceTableTemporary = true;
    Caption = 'Account Setup';
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Intro)
            {
                Caption = 'Welcome';
                InstructionalText = 'Set up the account.';
            }
            group(Details)
            {
                Caption = 'Account';
                field(LabelCtl; Rec.Label)
                {
                    ApplicationArea = All;
                    Caption = 'Account Name';
                    ToolTip = 'Specifies the account name.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(BackAction)
            {
                ApplicationArea = All;
                Caption = 'Back';
                Enabled = BackEnabled;
                InFooterBar = true;

                trigger OnAction()
                begin
                    Step -= 1;
                    BackEnabled := Step > 1;
                end;
            }
            action(NextAction)
            {
                ApplicationArea = All;
                Caption = 'Next';
                Enabled = NextEnabled;
                InFooterBar = true;

                trigger OnAction()
                begin
                    Step += 1;
                    BackEnabled := Step > 1;
                end;
            }
            action(FinishAction)
            {
                ApplicationArea = All;
                Caption = 'Finish';
                InFooterBar = true;

                trigger OnAction()
                begin
                    Step := 99;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Step := 1;
        NextEnabled := true;
    end;

    var
        Step: Integer;
        BackEnabled: Boolean;
        NextEnabled: Boolean;
}

page 57257 "PGOR Document Temp"
{
    PageType = Document;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57258 "PGOR List Temp"
{
    PageType = List;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LabelCtl; Rec.Label) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57259 "PGOR ListPlus Temp"
{
    PageType = ListPlus;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57260 "PGOR StandardDialog Temp"
{
    PageType = StandardDialog;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57261 "PGOR Worksheet Temp"
{
    PageType = Worksheet;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LabelCtl; Rec.Label) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57262 "PGOR Nav Caption"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Setting";
    SourceTableTemporary = true;
    Caption = 'Account Setup';

    layout
    {
        area(Content)
        {
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

codeunit 57292 "PGOR Page Facts Test"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Numbered: Record "PGOR Numbered";
        Coded: Record "PGOR Coded";
    begin
        Numbered.DeleteAll();
        Coded.DeleteAll();
    end;

    local procedure NumberedRows() Rows: Text
    var
        Numbered: Record "PGOR Numbered";
    begin
        if Numbered.FindSet() then
            repeat
                Rows += Format(Numbered.No) + ':' + Numbered.Label + ' ';
            until Numbered.Next() = 0;
    end;

    local procedure CodedRows() Rows: Text
    var
        Coded: Record "PGOR Coded";
    begin
        if Coded.FindSet() then
            repeat
                Rows += Coded.Code + ':' + Coded.Label + ' ';
            until Coded.Next() = 0;
    end;

    [TryFunction]
    local procedure TrySetP57240(var P: TestPage "PGOR Nav Base")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57240(var P: TestPage "PGOR Nav Base")
    begin
        P.Close();
    end;

    [Test]
    procedure NavBase_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Base";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57240(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57240(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57241(var P: TestPage "PGOR Nav Group")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57241(var P: TestPage "PGOR Nav Group")
    begin
        P.Close();
    end;

    [Test]
    procedure NavGroup_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Group";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57241(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57241(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57242(var P: TestPage "PGOR Nav FooterNext")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57242(var P: TestPage "PGOR Nav FooterNext")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNextActionP57242(var P: TestPage "PGOR Nav FooterNext")
    begin
        P.NextAction.Invoke();
    end;

    [Test]
    procedure NavFooterNext_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav FooterNext";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57242(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57242(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure NavFooterNext_InvokeNext_SetValue_Close()
    var
        P: TestPage "PGOR Nav FooterNext";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TryNextActionP57242(P) then
            Observer.Observe('NextAction', 'ok')
        else
            Observer.ObserveError('NextAction error');
        Observer.Observe('shown label after NextAction', P.LabelCtl.Value());
        if TrySetP57242(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57242(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('NextAction', 'ok');
        Observer.Expect('shown label after NextAction', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57243(var P: TestPage "PGOR Nav BackNextFinish")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57243(var P: TestPage "PGOR Nav BackNextFinish")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNextActionP57243(var P: TestPage "PGOR Nav BackNextFinish")
    begin
        P.NextAction.Invoke();
    end;

    [Test]
    procedure NavBackNextFinish_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav BackNextFinish";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57243(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57243(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure NavBackNextFinish_InvokeNext_SetValue_Close()
    var
        P: TestPage "PGOR Nav BackNextFinish";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TryNextActionP57243(P) then
            Observer.Observe('NextAction', 'ok')
        else
            Observer.ObserveError('NextAction error');
        Observer.Observe('shown label after NextAction', P.LabelCtl.Value());
        if TrySetP57243(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57243(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('NextAction', 'ok');
        Observer.Expect('shown label after NextAction', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57244(var P: TestPage "PGOR Nav CtlCaption")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57244(var P: TestPage "PGOR Nav CtlCaption")
    begin
        P.Close();
    end;

    [Test]
    procedure NavCtlCaption_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav CtlCaption";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57244(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57244(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57245(var P: TestPage "PGOR Nav CtlToolTip")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57245(var P: TestPage "PGOR Nav CtlToolTip")
    begin
        P.Close();
    end;

    [Test]
    procedure NavCtlToolTip_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav CtlToolTip";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57245(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57245(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57246(var P: TestPage "PGOR Nav CtlInstr")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57246(var P: TestPage "PGOR Nav CtlInstr")
    begin
        P.Close();
    end;

    [Test]
    procedure NavCtlInstr_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav CtlInstr";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57246(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57246(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57247(var P: TestPage "PGOR Nav TableCaption")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57247(var P: TestPage "PGOR Nav TableCaption")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTableCaption_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav TableCaption";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57247(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57247(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57248(var P: TestPage "PGOR Nav InitValue")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57248(var P: TestPage "PGOR Nav InitValue")
    begin
        P.Close();
    end;

    [Test]
    procedure NavInitValue_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav InitValue";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57248(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57248(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', 'Init');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57249(var P: TestPage "PGOR Nav FieldCaption")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57249(var P: TestPage "PGOR Nav FieldCaption")
    begin
        P.Close();
    end;

    [Test]
    procedure NavFieldCaption_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav FieldCaption";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57249(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57249(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57250(var P: TestPage "PGOR Nav DelayedInsert")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57250(var P: TestPage "PGOR Nav DelayedInsert")
    begin
        P.Close();
    end;

    [Test]
    procedure NavDelayedInsert_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav DelayedInsert";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57250(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57250(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57251(var P: TestPage "PGOR Nav NoInsert")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57251(var P: TestPage "PGOR Nav NoInsert")
    begin
        P.Close();
    end;

    [Test]
    procedure NavNoInsert_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav NoInsert";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57251(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57251(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57252(var P: TestPage "PGOR Nav NoModify")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57252(var P: TestPage "PGOR Nav NoModify")
    begin
        P.Close();
    end;

    [Test]
    procedure NavNoModify_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav NoModify";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57252(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57252(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close error|text', 'Page cannot be saved.');
        Observer.Expect('Close error|code', 'TestWrapped');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57253(var P: TestPage "PGOR Nav Coded")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57253(var P: TestPage "PGOR Nav Coded")
    begin
        P.Close();
    end;

    [Test]
    procedure NavCoded_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Coded";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57253(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57253(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57254(var P: TestPage "PGOR Nav Pair")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57254(var P: TestPage "PGOR Nav Pair")
    begin
        P.Close();
    end;

    [Test]
    procedure NavPair_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Pair";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57254(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57254(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '0');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '0');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57255(var P: TestPage "PGOR Nav Typed")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57255(var P: TestPage "PGOR Nav Typed")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTyped_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Typed";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57255(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57255(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57256(var P: TestPage "PGOR Nav Wizard")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57256(var P: TestPage "PGOR Nav Wizard")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNextActionP57256(var P: TestPage "PGOR Nav Wizard")
    begin
        P.NextAction.Invoke();
    end;

    [Test]
    procedure NavWizard_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Wizard";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57256(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57256(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure NavWizard_InvokeNext_SetValue_Close()
    var
        P: TestPage "PGOR Nav Wizard";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TryNextActionP57256(P) then
            Observer.Observe('NextAction', 'ok')
        else
            Observer.ObserveError('NextAction error');
        Observer.Observe('shown label after NextAction', P.LabelCtl.Value());
        if TrySetP57256(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57256(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('NextAction', 'ok');
        Observer.Expect('shown label after NextAction', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57257(var P: TestPage "PGOR Document Temp")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57257(var P: TestPage "PGOR Document Temp")
    begin
        P.Close();
    end;

    [Test]
    procedure DocumentTemp_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Document Temp";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57257(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57257(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close error|text', 'The record in table PGOR Setting already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}''');
        Observer.Expect('Close error|code', 'TestWrapped');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57258(var P: TestPage "PGOR List Temp")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57258(var P: TestPage "PGOR List Temp")
    begin
        P.Close();
    end;

    [Test]
    procedure ListTemp_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR List Temp";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57258(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57258(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close error|text', 'The record in table PGOR Setting already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}''');
        Observer.Expect('Close error|code', 'TestWrapped');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57259(var P: TestPage "PGOR ListPlus Temp")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57259(var P: TestPage "PGOR ListPlus Temp")
    begin
        P.Close();
    end;

    [Test]
    procedure ListPlusTemp_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR ListPlus Temp";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57259(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57259(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close error|text', 'The record in table PGOR Setting already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}''');
        Observer.Expect('Close error|code', 'TestWrapped');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57260(var P: TestPage "PGOR StandardDialog Temp")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57260(var P: TestPage "PGOR StandardDialog Temp")
    begin
        P.Close();
    end;

    [Test]
    procedure StandardDialogTemp_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR StandardDialog Temp";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57260(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57260(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetTemp_OpenNew()
    var
        P: TestPage "PGOR Worksheet Temp";
    begin
        Initialize();
        asserterror P.OpenNew();
        Observer.ObserveError('OpenNew error');
        Observer.Expect('OpenNew error|text', 'The view mode ''Create'' is not supported by the page ID ''57261''.');
        Observer.Expect('OpenNew error|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57262(var P: TestPage "PGOR Nav Caption")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57262(var P: TestPage "PGOR Nav Caption")
    begin
        P.Close();
    end;

    [Test]
    procedure NavCaption_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Caption";
    begin
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57262(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57262(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

}
