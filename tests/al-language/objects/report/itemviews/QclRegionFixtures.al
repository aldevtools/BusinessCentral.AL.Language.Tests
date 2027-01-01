// Reports, tables and log codeunit of QCL Region Tests.
table 99505 "QCL VR Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 99506 "QCL VR State"
{
    SingleInstance = true;

    var
        Trace: Text;
        FormText: Text;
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
}

report 99509 "QCL VR Region"
{
    ProcessingOnly = true;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; "QCL VR Row")
        {
            trigger OnAfterGetRecord()
            begin
                State.Log('Rec ' + Format(1234.5));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        State.Log('Validate ' + Format(1234.5));
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            State.Log('Open ' + Format(1234.5) + ' ' + CurrReport.FormatRegion());
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Log('Query ' + Format(1234.5) + ' ' + CurrReport.FormatRegion());
            exit(State.Closes());
        end;

        trigger OnClosePage()
        begin
            State.Log('Close ' + Format(1234.5) + ' ' + CurrReport.FormatRegion());
        end;
    }

    trigger OnInitReport()
    begin
        State.Log('Init ' + Format(1234.5));
    end;

    trigger OnPreReport()
    begin
        State.Log('Pre ' + Format(1234.5));
    end;

    var
        State: Codeunit "QCL VR State";
        Choice: Text;
}

report 99510 "QCL VR Items"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Parent; "QCL VR Row")
        {
            dataitem(Child; "QCL VR Row")
            {
                DataItemLink = Id = field(Id);

                trigger OnPreDataItem()
                begin
                    if State.Form() = 'group4' then begin
                        Child.FilterGroup(4);
                        Child.SetRange(Name, 'A');
                        Child.FilterGroup(0);
                    end;
                end;
            }
        }
        dataitem(Last; "QCL VR Row") { }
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

    var
        State: Codeunit "QCL VR State";
        Choice: Text;
}

reportextension 99502 "QCL VR Items One" extends "QCL VR Items"
{
    dataset
    {
        addlast(Parent)
        {
            dataitem(OneTop; "QCL VR Row")
            {
                RequestFilterFields = Name;

                dataitem(OneNested; "QCL VR Row")
                {
                    DataItemLink = Id = field(Id);
                }
            }
        }
    }
}

reportextension 99503 "QCL VR Items Two" extends "QCL VR Items"
{
    dataset
    {
        addfirst(Parent)
        {
            dataitem(TwoChild; "QCL VR Row")
            {
                DataItemLink = Id = field(Id);
                DataItemTableView = sorting(Id) where(Name = const('A'));
            }
        }
    }
}
