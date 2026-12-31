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

controladdin "LT CQN Args Addin"
{
    RequestedHeight = 50;
    RequestedWidth = 50;
    Scripts = 'controladdins/lt-p121.js';

    procedure Ping(N: Integer);
}

// Usercontrols with other kinds of character in their names, and calls whose argument calls a procedure.
page 90232 "LT CQN Args Card"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            usercontrol("CQN-Ctl"; "LT CQN Args Addin") { ApplicationArea = All; }
            usercontrol("CQN-Ⅻ"; "LT CQN Args Addin") { ApplicationArea = All; }
            usercontrol("CQN-काु"; "LT CQN Args Addin") { ApplicationArea = All; }
            usercontrol("CQN-q̇"; "LT CQN Args Addin") { ApplicationArea = All; }
            usercontrol("CQN-𠀀"; "LT CQN Args Addin") { ApplicationArea = All; }
            usercontrol("CQN-٣"; "LT CQN Args Addin") { ApplicationArea = All; }
            usercontrol("٣-CQN"; "LT CQN Args Addin") { ApplicationArea = All; }
            usercontrol("CQN-²½€–·"; "LT CQN Args Addin") { ApplicationArea = All; }
        }
    }

    var
        N: Integer;

    local procedure NextNo(): Integer
    begin
        N += 1;
        exit(N);
    end;

    local procedure Boom(): Integer
    begin
        Error('CQN BOOM');
    end;

    procedure Count(): Integer
    begin
        exit(N);
    end;

    procedure Call(Which: Integer)
    begin
        case Which of
            1:
                CurrPage."CQN-Ctl".Ping(NextNo);
            2:
                CurrPage."CQN-Ctl".Ping(NextNo());
            3:
                CurrPage."CQN-Ctl".Ping(Boom);
            4:
                CurrPage."CQN-Ctl".Ping(Boom());
            11:
                CurrPage."CQN-Ⅻ".Ping(1);
            12:
                CurrPage."CQN-काु".Ping(1);
            13:
                CurrPage."CQN-q̇".Ping(1);
            14:
                CurrPage."CQN-𠀀".Ping(1);
            15:
                CurrPage."CQN-٣".Ping(1);
            16:
                CurrPage."٣-CQN".Ping(1);
            17:
                CurrPage."CQN-²½€–·".Ping(1);
        end;
    end;
}
