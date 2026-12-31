// Fixtures for QclClearTests.al (test codeunit 98810 "QCL Tests"): table 98800, pages 98802 and 98803, page extension 98804,
// report 98805, and xmlport 98806 with a report of the same number. The log codeunit "QCL State" (98801) is SingleInstance and
// used only by test codeunit 98810.

table 98800 "QCL Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Code[10]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

// The log of one test, the step the trigger takes, the button a handler presses, and procedures that take a Boolean by
// reference.
codeunit 98801 "QCL State"
{
    SingleInstance = true;

    var
        Entries: Text;
        CurrentStep: Text;
        Press: Text;

    procedure Start(NewStep: Text)
    begin
        Entries := '';
        Press := '';
        CurrentStep := NewStep;
    end;

    procedure Step(): Text
    begin
        exit(CurrentStep);
    end;

    procedure SetButton(NewButton: Text)
    begin
        Press := NewButton;
    end;

    procedure Button(): Text
    begin
        exit(Press);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Log(): Text
    begin
        exit(Entries);
    end;

    procedure GiveTrue(var Value: Boolean)
    begin
        Value := true;
    end;

    procedure GiveFalse(var Value: Boolean)
    begin
        Value := false;
    end;

    procedure GiveNothing(var Value: Boolean)
    begin
        Add('given=' + Format(Value));
    end;
}

page 98802 "QCL Card"
{
    PageType = Card;
    SourceTable = "QCL Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
    begin
        State.Add('QC ' + Format(CloseAction));
        case State.Step() of
            'clear':
                Clear(Result);
            'clear-exit':
                begin
                    Clear(Result);
                    exit;
                end;
            'true-clear':
                begin
                    Result := true;
                    Clear(Result);
                end;
            'clear-true':
                begin
                    Clear(Result);
                    Result := true;
                end;
            'clearall':
                ClearAll();
            'give-true':
                State.GiveTrue(Result);
            'give-false':
                State.GiveFalse(Result);
            'give-nothing':
                State.GiveNothing(Result);
        end;
        State.Add('result=' + Format(Result));
    end;

    trigger OnClosePage()
    begin
        State.Add('CP');
    end;

    var
        State: Codeunit "QCL State";
}

page 98803 "QCL Host"
{
    PageType = Card;
    SourceTable = "QCL Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnClosePage()
    begin
        State.Add('CP');
    end;

    var
        State: Codeunit "QCL State";
}

pageextension 98804 "QCL Host Ext" extends "QCL Host"
{
    trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
    begin
        ExtState.Add('QC ' + Format(CloseAction));
        case ExtState.Step() of
            'clear':
                Clear(Result);
            'clear-exit':
                begin
                    Clear(Result);
                    exit;
                end;
            'true-clear':
                begin
                    Result := true;
                    Clear(Result);
                end;
            'clear-true':
                begin
                    Clear(Result);
                    Result := true;
                end;
            'clearall':
                ClearAll();
            'give-true':
                ExtState.GiveTrue(Result);
            'give-false':
                ExtState.GiveFalse(Result);
            'give-nothing':
                ExtState.GiveNothing(Result);
        end;
        ExtState.Add('result=' + Format(Result));
    end;

    var
        ExtState: Codeunit "QCL State";
}

report 98805 "QCL Report"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        begin
            State.Add('QC ' + Format(CloseAction));
            case State.Step() of
                'clear':
                    Clear(Result);
                'clear-exit':
                    begin
                        Clear(Result);
                        exit;
                    end;
                'true-clear':
                    begin
                        Result := true;
                        Clear(Result);
                    end;
                'clear-true':
                    begin
                        Clear(Result);
                        Result := true;
                    end;
                'clearall':
                    ClearAll();
                'give-true':
                    State.GiveTrue(Result);
                'give-false':
                    State.GiveFalse(Result);
                'give-nothing':
                    State.GiveNothing(Result);
            end;
            State.Add('result=' + Format(Result));
        end;

        trigger OnClosePage()
        begin
            State.Add('CP');
        end;
    }

    trigger OnPreReport()
    begin
        State.Add('PRE');
    end;

    var
        State: Codeunit "QCL State";
        Choice: Text[30];
}

// The xmlport and the report 98806 share their number: a RequestPageHandler can name the report only.
xmlport 98806 "QCL Port"
{
    Direction = Export;
    Format = VariableText;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "QCL Row")
            {
                fieldelement(No; Row.No) { }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            State.Add('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('QC ' + Format(CloseAction));
            case State.Step() of
                'exit':
                    exit;
                'false':
                    exit(false);
            end;
        end;

        trigger OnClosePage()
        begin
            State.Add('CP');
        end;
    }

    trigger OnInitXmlPort()
    begin
        State.Add('init');
    end;

    trigger OnPreXmlPort()
    begin
        State.Add('PRE');
    end;

    var
        State: Codeunit "QCL State";
        Choice: Text[30];
}

report 98806 "QCL Port Number"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    var
        Choice: Text[30];
}
