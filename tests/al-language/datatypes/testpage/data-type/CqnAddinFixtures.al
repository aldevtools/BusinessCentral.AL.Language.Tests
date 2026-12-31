// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-addin-object
// Scope: in-scope
// Fixtures for codeunit 90232 "LT CQN Tests" (CqnAddIn.al): a card whose usercontrols have quoted names with characters other than
// letters, digits and spaces, and a page extension that adds one more. Each action calls a procedure of one of them.
// Not a test file.
// BC versions: 27, 28, 29

controladdin "LT CQN Addin"
{
    RequestedHeight = 50;
    RequestedWidth = 50;
    Scripts = 'controladdins/lt-p121.js';

    procedure Ping();
}

page 90230 "LT CQN Card"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            usercontrol("CQN-Ctl"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
            usercontrol("CQN.Ctl"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
            usercontrol("CQN;Ctl"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
            usercontrol("CQN ""Q"" Ctl"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
            usercontrol("CQN (%1) /&<x>"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
            usercontrol("CQN Ctl é"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
            usercontrol("N1!#$%&'()*+,-./"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
            usercontrol("N2:;<=>?@[\]^_`{|}~"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
            usercontrol("5N x"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Hyphen)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."CQN-Ctl".Ping();
                end;
            }
            action(HyphenOtherCase)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    currpage."cqn-ctl".Ping();
                end;
            }
            action(Dot)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."CQN.Ctl".Ping();
                end;
            }
            action(Semicolon)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."CQN;Ctl".Ping();
                end;
            }
            action(DoubledQuote)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."CQN ""Q"" Ctl".Ping();
                end;
            }
            action(Punctuation)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."CQN (%1) /&<x>".Ping();
                end;
            }
            action(NonAscii)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."CQN Ctl é".Ping();
                end;
            }
            action(AsciiLow)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."N1!#$%&'()*+,-./".Ping();
                end;
            }
            action(AsciiHigh)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."N2:;<=>?@[\]^_`{|}~".Ping();
                end;
            }
            action(LeadingDigit)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."5N x".Ping();
                end;
            }
        }
    }
}

pageextension 90231 "LT CQN Card Ext" extends "LT CQN Card"
{
    layout
    {
        addlast(Content)
        {
            usercontrol("CQN-Ext Ctl"; "LT CQN Addin")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(ExtHyphen)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage."CQN-Ext Ctl".Ping();
                end;
            }
        }
    }
}
