// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Cross-app bases of the letter head cells (al-runner issue 6924, runner pull request 10995): reports with RDLCLayout and WordLayout,
// DefaultLayout, EnableExternalImages and a request page whose OnInit sets a control. Three of them are extended by reportextensions
// of the main app (tests/al-language/objects/report/general/RhlExtObjects.al); 87873 has no extension. All write to the SingleInstance
// log 87874, which also holds the mode the request page handler of the test uses. Tests: the RHL_* cells at the end of codeunit
// 97205 "LT OR RpExt Own Record" (tests/al-language/datatypes/report/data-type/W3RpExtRequestPage.al).

// local object: the log the base reports here and their extensions in the main app both write to, so one log keeps the trigger order.
codeunit 87874 "XA RHL Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        HandlerMode: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    procedure SetMode(NewMode: Integer)
    begin
        HandlerMode := NewMode;
    end;

    procedure Mode(): Integer
    begin
        exit(HandlerMode);
    end;
}

// local object: the report is under test (the base of the letter head shape: base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape)).
report 87870 "XA RHL Base Rdlc Ext"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    EnableExternalImages = true;
    RDLCLayout = 'RhlXColsBase.rdl';
    WordLayout = 'RhlXColsBase.docx';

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

// local object: the report is under test (the base of the letter head shape: base in XApp A, extension in this app with only RDLCLayout).
report 87871 "XA RHL Base Rdlc LayoutOnly"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    EnableExternalImages = true;
    RDLCLayout = 'RhlXLayoutOnlyBase.rdl';
    WordLayout = 'RhlXLayoutOnlyBase.docx';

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

// local object: the report is under test (the base of the letter head shape: as XCols with DefaultLayout = Word on the base).
report 87872 "XA RHL Base Word Ext"
{
    UsageCategory = None;
    DefaultLayout = Word;
    EnableExternalImages = true;
    RDLCLayout = 'RhlXWordDefaultBase.rdl';
    WordLayout = 'RhlXWordDefaultBase.docx';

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

// local object: the report is under test (the base of the letter head shape: base in XApp A without an extension (control)).
report 87873 "XA RHL Base No Ext"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    EnableExternalImages = true;
    RDLCLayout = 'RhlXNoExtBase.rdl';
    WordLayout = 'RhlXNoExtBase.docx';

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
