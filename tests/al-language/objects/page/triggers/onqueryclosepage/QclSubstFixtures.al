// Fixtures for QclSubstTests.al (test codeunit 99868 "QCL Subst Tests"): reports 99868 and 99869, subscriber codeunit 99867. The
// log codeunit "QCL Subst State" (99866) is SingleInstance and used only by test codeunit 99868.

codeunit 99866 "QCL Subst State"
{
    SingleInstance = true;

    var
        Trace: Text;
        Answer: Boolean;

    procedure Start(NewAnswer: Boolean)
    begin
        Trace := '';
        Answer := NewAnswer;
    end;

    procedure Says(): Boolean
    begin
        exit(Answer);
    end;

    procedure Add(Entry: Text)
    begin
        Trace += Entry + ';';
    end;

    procedure Log(): Text
    begin
        exit(Trace);
    end;
}

// The report the test starts. Its trigger answers what the test asks for.
report 99868 "QCL S Source"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Num; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                State.Add('S' + Format(Num.Number));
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
            State.Add('S Q ' + Format(CloseAction) + ' ' + Choice);
            exit(State.Says());
        end;

        trigger OnClosePage()
        begin
            State.Add('S C');
        end;
    }

    trigger OnInitReport()
    begin
        State.Add('S Init');
    end;

    trigger OnPreReport()
    begin
        State.Add('S Pre=' + Choice);
    end;

    trigger OnPostReport()
    begin
        State.Add('S Post=' + Choice);
    end;

    var
        State: Codeunit "QCL Subst State";
        Choice: Text;
}

// The substitute. Its trigger answers what the test asks for.
report 99869 "QCL S Target"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Num; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                State.Add('T' + Format(Num.Number));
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
            State.Add('T Q ' + Format(CloseAction) + ' ' + Choice);
            exit(State.Says());
        end;

        trigger OnClosePage()
        begin
            State.Add('T C');
        end;
    }

    trigger OnInitReport()
    begin
        State.Add('T Init');
    end;

    trigger OnPreReport()
    begin
        State.Add('T Pre=' + Choice);
    end;

    trigger OnPostReport()
    begin
        State.Add('T Post=' + Choice);
    end;

    var
        State: Codeunit "QCL Subst State";
        Choice: Text;
}

// Manual: only a test that binds it substitutes.
codeunit 99867 "QCL Subst Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure OnSubstituteReport(ReportId: Integer; RunMode: Option Normal,ParametersOnly,Execute,Print,SaveAs,RunModal; RequestPageXml: Text; RecordRef: RecordRef; var NewReportId: Integer)
    var
        State: Codeunit "QCL Subst State";
    begin
        if ReportId <> Report::"QCL S Source" then
            exit;
        State.Add('Sub(' + Format(RunMode) + ')');
        NewReportId := Report::"QCL S Target";
    end;
}
