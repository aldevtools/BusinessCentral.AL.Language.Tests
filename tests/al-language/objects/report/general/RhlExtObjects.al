// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Report extensions of the letter head cells (al-runner issue 6924, runner pull request 10995): RDLCLayout on a base report with
// RDLC and Word layouts and a request page, with or without an added column and modify(Lines) triggers. Three extend reports of
// XApp A (tests/al-language-xapp-a/RhlXaObjects.al), one extends report 87880 of this app (same-app control). Tests: the RHL_*
// cells at the end of codeunit 97205 "LT OR RpExt Own Record" (W3RpExtRequestPage.al).

// local object: the report is under test (the base of the letter head shape: as XCols with base and extension both in this app (control for the app boundary)).
report 87880 "LT RHL Base Rdlc Same App"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    EnableExternalImages = true;
    RDLCLayout = './reports/extensions/RhlSameAppBase.rdl';
    WordLayout = './reports/extensions/RhlSameAppBase.docx';

    dataset
    {
        dataitem(RhlHead; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(HeadNo; Number) { }
            dataitem(Lines; Integer)
            {
                DataItemTableView = where(Number = filter(1 .. 2));
                column(LineNo; Number) { }

                trigger OnPreDataItem()
                begin
                    RhlLog.Add('base Lines Pre');
                end;

                trigger OnAfterGetRecord()
                begin
                    RhlLog.Add('base Line ' + Format(Lines.Number));
                end;
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(RhlOptions)
                {
                    field(RhlLetterCtl; Letter)
                    {
                        ApplicationArea = All;
                        Caption = 'Print letterhead';
                    }
                }
            }
        }

        trigger OnInit()
        begin
            Letter := true;
            RhlLog.Add('base rp Init');
        end;

        trigger OnOpenPage()
        begin
            RhlLog.Add('base rp Open letter=' + Format(Letter));
        end;
    }

    trigger OnInitReport()
    begin
        RhlLog.Add('base InitReport');
    end;

    trigger OnPreReport()
    begin
        RhlLog.Add('base PreReport letter=' + Format(Letter));
    end;

    trigger OnPostReport()
    begin
        RhlLog.Add('base PostReport');
    end;

    var
        RhlLog: Codeunit "XA RHL Log";
        Letter: Boolean;
}

// local object: the reportextension is under test (RDLCLayout, an added column and modify(Lines) triggers on "XA RHL Base Rdlc Ext").
reportextension 87881 "LT RHL Ext Rdlc Cols" extends "XA RHL Base Rdlc Ext"
{
    RDLCLayout = './reports/extensions/RhlXColsExt.rdl';

    dataset
    {
        add(Lines)
        {
            column(RhlExtLineText; ExtLineText) { }
        }
        modify(Lines)
        {
            trigger OnBeforePreDataItem()
            begin
                RhlLog.Add('ext Lines BeforePre');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                ExtLineText := 'ext ' + Format(Lines.Number);
                RhlLog.Add('ext Line ' + Format(Lines.Number));
            end;
        }
    }

    var
        RhlLog: Codeunit "XA RHL Log";
        ExtLineText: Text;
}

// local object: the reportextension is under test (only an RDLCLayout property on a base report of another app).
reportextension 87882 "LT RHL Ext Rdlc LayoutOnly" extends "XA RHL Base Rdlc LayoutOnly"
{
    RDLCLayout = './reports/extensions/RhlXLayoutOnlyExt.rdl';
}

// local object: the reportextension is under test (RDLCLayout, an added column and modify(Lines) triggers on "XA RHL Base Word Ext").
reportextension 87883 "LT RHL Ext Rdlc On Word" extends "XA RHL Base Word Ext"
{
    RDLCLayout = './reports/extensions/RhlXWordDefaultExt.rdl';

    dataset
    {
        add(Lines)
        {
            column(RhlExtLineText; ExtLineText) { }
        }
        modify(Lines)
        {
            trigger OnBeforePreDataItem()
            begin
                RhlLog.Add('ext Lines BeforePre');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                ExtLineText := 'ext ' + Format(Lines.Number);
                RhlLog.Add('ext Line ' + Format(Lines.Number));
            end;
        }
    }

    var
        RhlLog: Codeunit "XA RHL Log";
        ExtLineText: Text;
}

// local object: the reportextension is under test (RDLCLayout, an added column and modify(Lines) triggers on "LT RHL Base Rdlc Same App").
reportextension 87884 "LT RHL Ext Rdlc Same App" extends "LT RHL Base Rdlc Same App"
{
    RDLCLayout = './reports/extensions/RhlSameAppExt.rdl';

    dataset
    {
        add(Lines)
        {
            column(RhlExtLineText; ExtLineText) { }
        }
        modify(Lines)
        {
            trigger OnBeforePreDataItem()
            begin
                RhlLog.Add('ext Lines BeforePre');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                ExtLineText := 'ext ' + Format(Lines.Number);
                RhlLog.Add('ext Line ' + Format(Lines.Number));
            end;
        }
    }

    var
        RhlLog: Codeunit "XA RHL Log";
        ExtLineText: Text;
}
