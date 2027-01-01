// Reports, tables and log codeunit of QCL View Tests.
table 99503 "QCL VS Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Code[10]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Name) { }
    }
}

codeunit 99500 "QCL VS State"
{
    SingleInstance = true;

    var
        Trace: Text;
        CurrentForm: Text;
        LetsClose: Boolean;

    procedure Start(NewForm: Text; NewLetsClose: Boolean)
    begin
        Trace := '';
        CurrentForm := NewForm;
        LetsClose := NewLetsClose;
    end;

    procedure Form(): Text
    begin
        exit(CurrentForm);
    end;

    procedure Closes(): Boolean
    begin
        exit(LetsClose);
    end;

    procedure Log(Entry: Text)
    begin
        Trace += Entry + ';';
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;
}

codeunit 99501 "QCL VS Target"
{
    procedure Nothing()
    begin
    end;
}

report 99500 "QCL VS Main"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "QCL VS Row")
        {
            trigger OnPreDataItem()
            begin
                Note('Item');
                if Places() then
                    State.Log('k=' + Row.CurrentKey());
            end;

            trigger OnAfterGetRecord()
            begin
                Note('Rec' + Format(Row.Id));
                if Row.Id = 1 then
                    Step('rec');
            end;

            trigger OnPostDataItem()
            begin
                Note('ItemEnd');
            end;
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
            Note('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('Query');
            exit(State.Closes());
        end;
    }

    trigger OnPreReport()
    begin
        Count += 1;
        Note('Pre');
        if Places() then
            Row.SetCurrentKey(Name);
        Step('pre');
    end;

    trigger OnPostReport()
    begin
        Note('Post');
        Step('post');
    end;

    var
        State: Codeunit "QCL VS State";
        Choice: Text;
        Count: Integer;

    procedure GetCount(): Integer
    begin
        exit(Count);
    end;

    procedure RunsItself()
    begin
        RunModal();
    end;

    local procedure Places(): Boolean
    begin
        exit(CopyStr(State.Form(), 1, 2) = 'n-');
    end;

    local procedure Note(Place: Text)
    begin
        case State.Form() of
            'window':
                State.Log(Place + ' ' + Format(CurrReport.UseRequestPage()));
            'preview':
                State.Log(Place + ' ' + Format(CurrReport.Preview()));
            'target':
                State.Log(Place + ' ' + Format(CurrReport.TargetFormat()));
            else
                State.Log(Place);
        end;
    end;

    local procedure Step(Place: Text)
    begin
        if State.Form() = 'error-' + Place then
            Error('stop in %1', Place);
        if State.Form() = 'itself-' + Place then
            RunsItself();
        case State.Form() of
            'n-save-' + Place:
                SavesOther();
            'n-savevar-' + Place:
                SavesOtherVariable();
            'n-run-' + Place:
                Report.Run(Report::"QCL VS Process", false);
            'n-execute-' + Place:
                Report.Execute(Report::"QCL VS Process", '');
            'n-params-' + Place:
                if Report.RunRequestPage(Report::"QCL VS Process") = '' then
                    State.Log('o none');
            else
                exit;
        end;
        State.Log('back ' + Format(CurrReport.UseRequestPage()));
    end;

    local procedure SavesOther()
    var
        Blob: Codeunit "Temp Blob";
        Stream: OutStream;
    begin
        Blob.CreateOutStream(Stream);
        if not Report.SaveAs(Report::"QCL VS Other", '', ReportFormat::Xml, Stream) then
            State.Log('o false');
    end;

    local procedure SavesOtherVariable()
    var
        Blob: Codeunit "Temp Blob";
        Other: Report "QCL VS Other";
        Stream: OutStream;
    begin
        Blob.CreateOutStream(Stream);
        if not Other.SaveAs('', ReportFormat::Xml, Stream) then
            State.Log('o false');
    end;
}

// A report with output: a trigger of QCL VS Main saves it.

permissionset 99500 "QCL VS No Report"
{
    Assignable = true;
    Permissions = tabledata "QCL VS Row" = RIMD, table "QCL VS Row" = X, codeunit "QCL VS State" = X;
}

report 99501 "QCL VS Other"
{
    dataset
    {
        dataitem(Row; "QCL VS Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                State.Log('o k=' + Row.CurrentKey() + ' ' + Format(Row.Ascending()) + ' f=' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log('o' + Format(Row.Id));
            end;
        }
    }

    trigger OnPreReport()
    begin
        Row.SetCurrentKey(Name);
        Row.Ascending(false);
        Row.SetRange(Id, 1, 2);
    end;

    var
        State: Codeunit "QCL VS State";
}

// The same steps without output: a trigger of QCL VS Main runs it.

report 99502 "QCL VS Process"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "QCL VS Row")
        {
            trigger OnPreDataItem()
            begin
                State.Log('o k=' + Row.CurrentKey() + ' ' + Format(Row.Ascending()) + ' f=' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log('o' + Format(Row.Id));
            end;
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
        Row.SetCurrentKey(Name);
        Row.Ascending(false);
        Row.SetRange(Id, 1, 2);
    end;

    var
        State: Codeunit "QCL VS State";
        Choice: Text;
}

report 99503 "QCL VS No Page"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "QCL VS Row")
        {
            trigger OnPreDataItem()
            begin
                State.Log('Item ' + Format(CurrReport.UseRequestPage()));
            end;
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
            State.Log('Query ' + Format(CurrReport.UseRequestPage()));
            exit(false);
        end;
    }

    trigger OnPreReport()
    begin
        State.Log('Pre ' + Format(CurrReport.UseRequestPage()));
    end;

    trigger OnPostReport()
    begin
        State.Log('Post ' + Format(CurrReport.UseRequestPage()));
    end;

    var
        State: Codeunit "QCL VS State";
        Choice: Text;
}

report 99504 "QCL VS Nested"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "QCL VS Row")
        {
            trigger OnPreDataItem()
            begin
                Changes('item');
                State.Log('Item k=' + Row.CurrentKey() + ' f=' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log('Rec' + Format(Row.Id));
            end;
        }
        dataitem(Parent; "QCL VS Row")
        {
            DataItemTableView = sorting(Id);

            dataitem(Child; "QCL VS Row")
            {
                DataItemLink = Id = field(Id);

                trigger OnPreDataItem()
                begin
                    Changes('child');
                    State.Log('Child k=' + Child.CurrentKey() + ' f=' + Child.GetFilters());
                end;

                trigger OnAfterGetRecord()
                begin
                    State.Log('Child' + Format(Child.Id));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                State.Log('Parent' + Format(Parent.Id));
            end;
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
            exit(false);
        end;
    }

    trigger OnPreReport()
    begin
        Changes('pre');
        State.Log('Pre');
    end;

    trigger OnPostReport()
    begin
        Changes('post');
        State.Log('Post');
    end;

    var
        State: Codeunit "QCL VS State";
        Choice: Text;

    local procedure Changes(Place: Text)
    begin
        case State.Form() of
            'range-' + Place:
                Child.SetRange(Name, 'A');
            'key-' + Place:
                Child.SetCurrentKey(Name);
        end;
    end;
}

report 99505 "QCL VS Added"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "QCL VS Row")
        {
            trigger OnAfterGetRecord()
            begin
                State.Log('Rec' + Format(Row.Id));
            end;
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
            exit(false);
        end;
    }

    trigger OnPreReport()
    begin
        State.Log('Pre');
    end;

    trigger OnPostReport()
    begin
        State.Log('Post');
    end;

    var
        State: Codeunit "QCL VS State";
        Choice: Text;
}

reportextension 99500 "QCL VS Added Ext" extends "QCL VS Added"
{
    dataset
    {
        addlast(Row)
        {
            dataitem(AddedChild; "QCL VS Row")
            {
                DataItemLink = Id = field(Id);

                trigger OnPreDataItem()
                begin
                    if ExtState.Form() = 'range-item' then
                        AddedChild.SetRange(Name, 'A');
                end;

                trigger OnAfterGetRecord()
                begin
                    ExtState.Log('AddedChild' + Format(AddedChild.Id));
                end;
            }
        }
    }

    trigger OnPreReport()
    begin
        ExtState.Log('ExtPre');
        if ExtState.Form() = 'range-pre' then
            AddedChild.SetRange(Name, 'A');
    end;

    trigger OnPostReport()
    begin
        ExtState.Log('ExtPost');
    end;

    var
        ExtState: Codeunit "QCL VS State";
}

report 99506 "QCL VS Region"
{
    ProcessingOnly = true;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; "QCL VS Row")
        {
            trigger OnAfterGetRecord()
            begin
                State.Log('Rec ' + Format(1234.5) + ' ' + CurrReport.FormatRegion());
            end;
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
            State.Log('Query ' + Format(1234.5));
            exit(false);
        end;
    }

    trigger OnPreReport()
    begin
        State.Log('Pre ' + Format(1234.5) + ' ' + CurrReport.FormatRegion());
    end;

    trigger OnPostReport()
    begin
        State.Log('Post ' + Format(1234.5) + ' ' + CurrReport.FormatRegion());
    end;

    var
        State: Codeunit "QCL VS State";
        Choice: Text;
}

report 99507 "QCL VS View"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "QCL VS Row")
        {
            DataItemTableView = sorting(Name) order(descending);

            trigger OnPreDataItem()
            begin
                State.Log('k=' + Row.CurrentKey() + ' ' + Format(Row.Ascending()) + ' g=' + Format(Row.FilterGroup()) + ' m=' + Format(Row.MarkedOnly()) + ' f=' + Row.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log(Format(Row.Id));
            end;
        }
    }

    trigger OnPreReport()
    begin
        case State.Form() of
            'key':
                Row.SetCurrentKey(Id);
            'ascending':
                Row.Ascending(true);
            'mark':
                begin
                    Row.Get(1);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
            'group':
                Row.FilterGroup(2);
        end;
    end;

    var
        State: Codeunit "QCL VS State";
}
