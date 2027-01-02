// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-applicationarea-property
// Scope: in-scope
// Fixtures used: none
// local object: where the property stands on the actions is what the file checks.
// Probe: a compile check (al-runner issue 12957, the AL compilers of BC 27, 28 and 29): ApplicationArea that compiles next to
// the AL0124 cases (must-not-compile 6640 to 6646). It stands on an action, customaction and fileuploadaction, in a page
// extension's modify of an action and a fileuploadaction, and in a report extension's modify of an action group, action
// and separator. The file runs no test; it only has to compile.
// BC versions: 27 and newer
page 89950 "PG Action AA Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    actions
    {
        area(Processing)
        {
            group(BaseGroup)
            {
                action(BaseAction)
                {
                    ApplicationArea = All;
                    trigger OnAction()
                    begin
                    end;
                }
            }
            separator(BaseSeparator) { }
            customaction(Flow)
            {
                ApplicationArea = All;
                CustomActionType = FlowTemplate;
                FlowTemplateId = '11111111-2222-3333-4444-555555555555';
            }
            fileuploadaction(Upload)
            {
                ApplicationArea = All;
                trigger OnAction(files: List of [FileUpload])
                begin
                end;
            }
        }
        area(Promoted)
        {
            actionref(BaseRef; BaseAction) { }
        }
    }
}

pageextension 89950 "PG Action AA Card Ext" extends "PG Action AA Card"
{
    actions
    {
        modify(BaseAction) { ApplicationArea = All; }
        modify(Upload) { ApplicationArea = All; }
    }
}

report 89950 "PG Action AA Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        actions
        {
            area(Processing)
            {
                group(BaseGroup)
                {
                    action(BaseAction)
                    {
                        ApplicationArea = All;
                        trigger OnAction()
                        begin
                        end;
                    }
                }
                separator(BaseSeparator) { }
            }
        }
    }
}

reportextension 89950 "PG Action AA Report Ext" extends "PG Action AA Report"
{
    requestpage
    {
        actions
        {
            modify(BaseGroup) { ApplicationArea = All; }
            modify(BaseAction) { ApplicationArea = All; }
            modify(BaseSeparator) { ApplicationArea = All; }
        }
    }
}
