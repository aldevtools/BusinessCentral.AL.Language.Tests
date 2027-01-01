// Reports, tables and log codeunit of QCL Kinds Tests.
table 99752 "QCL VK Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }
}

codeunit 99759 "QCL VK State"
{
    SingleInstance = true;

    var
        FormText: Text;
        Trace: Text;
        Close: Boolean;

    procedure Start(NewForm: Text; NewClose: Boolean)
    begin
        FormText := NewForm;
        Close := NewClose;
        Trace := '';
    end;

    procedure Form(): Text
    begin
        exit(FormText);
    end;

    procedure Closes(): Boolean
    begin
        exit(Close);
    end;

    procedure Log(Line: Text)
    begin
        Trace += Line + ';';
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;

    procedure Change(var Row: Record "QCL VK Row")
    begin
        case FormText of
            'key':
                begin
                    Row.SetCurrentKey(Name);
                    Row.Ascending(false);
                end;
            'mark':
                begin
                    Row.Get(1);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
            'group':
                Row.FilterGroup(2);
            'hidden':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Name, 'A');
                    Row.FilterGroup(0);
                end;
        end;
    end;

    procedure View(Item: Text; var Row: Record "QCL VK Row")
    begin
        Log(Item + ' k=' + Row.CurrentKey() + ' ' + Format(Row.Ascending()) + ' g=' + Format(Row.FilterGroup()) + ' m=' + Format(Row.MarkedOnly()) + ' f=' + Row.GetFilters());
    end;
}

report 99758 "QCL VK Kinds"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Parent; "QCL VK Row")
        {
            DataItemTableView = where(Id = const(1));

            dataitem(Child; "QCL VK Row")
            {
                trigger OnPreDataItem()
                begin
                    State.View('Child', Child);
                end;

                trigger OnAfterGetRecord()
                begin
                    State.Log('c' + Format(Child.Id));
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
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(State.Closes());
        end;
    }

    trigger OnPreReport()
    begin
        State.Change(Child);
    end;

    trigger OnPostReport()
    begin
        State.View('Post', Child);
    end;

    var
        State: Codeunit "QCL VK State";
        Choice: Text;
}

reportextension 99751 "QCL VK Kinds Ext" extends "QCL VK Kinds"
{
    dataset
    {
        addlast(Parent)
        {
            dataitem(Added; "QCL VK Row")
            {
                trigger OnPreDataItem()
                begin
                    ExtState.View('Added', Added);
                end;

                trigger OnAfterGetRecord()
                begin
                    ExtState.Log('a' + Format(Added.Id));
                end;
            }
        }
    }

    trigger OnPreReport()
    begin
        ExtState.Change(Added);
    end;

    var
        ExtState: Codeunit "QCL VK State";
}
