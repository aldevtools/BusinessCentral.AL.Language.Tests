// A named return value that the trigger never assigns: it is read, then the trigger ends with a plain exit
// or runs to its end.
page 92781 "QCE Card Unset"
{
    PageType = Card;
    SourceTable = "QCE Row";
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
        State.Add('QC ' + Format(CloseAction) + ' result=' + Format(Result));
        if State.First() then
            exit;
    end;

    trigger OnClosePage()
    begin
        State.Add('CP');
    end;

    var
        State: Codeunit "QCE State";
}

report 92782 "QCE Src Unset"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "QCE Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        begin
            State.Add('QC ' + Format(CloseAction) + ' result=' + Format(Result));
            if State.First() then
                exit;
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
        State: Codeunit "QCE State";
}

report 92783 "QCE Plain Unset"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NameCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        begin
            State.Add('QC ' + Format(CloseAction) + ' result=' + Format(Result));
            if State.First() then
                exit;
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
        State: Codeunit "QCE State";
        Choice: Text;
}
