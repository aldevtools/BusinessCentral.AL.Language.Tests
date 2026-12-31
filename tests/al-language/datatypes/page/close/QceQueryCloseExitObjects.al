// Objects of the QCE cells: one card page, one request page with a source table and one without, per form of the
// OnQueryClosePage trigger.
table 92760 "QCE Row"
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

// The log of one test, the flags a trigger reads, and the button a handler presses.
codeunit 92761 "QCE State"
{
    SingleInstance = true;

    var
        Entries: Text;
        Exits: Boolean;
        Answers: Boolean;
        Press: Text;

    procedure Start(UseFirst: Boolean; UseSecond: Boolean)
    begin
        Entries := '';
        Press := '';
        Exits := UseFirst;
        Answers := UseSecond;
    end;

    procedure First(): Boolean
    begin
        exit(Exits);
    end;

    procedure Second(): Boolean
    begin
        exit(Answers);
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
}

page 92762 "QCE Card Absent"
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

    trigger OnClosePage()
    begin
        State.Add('CP');
    end;

    var
        State: Codeunit "QCE State";
}

page 92763 "QCE Card Fall"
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

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        State.Add('QC ' + Format(CloseAction));
    end;

    trigger OnClosePage()
    begin
        State.Add('CP');
    end;

    var
        State: Codeunit "QCE State";
}

page 92764 "QCE Card Only"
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

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit;
    end;

    trigger OnClosePage()
    begin
        State.Add('CP');
    end;

    var
        State: Codeunit "QCE State";
}

page 92765 "QCE Card IfExit"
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

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        State.Add('QC ' + Format(CloseAction));
        if State.First() then
            exit;
        exit(false);
    end;

    trigger OnClosePage()
    begin
        State.Add('CP');
    end;

    var
        State: Codeunit "QCE State";
}

page 92766 "QCE Card Literal"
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

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        State.Add('QC ' + Format(CloseAction));
        if State.First() then
            exit(true);
        exit(false);
    end;

    trigger OnClosePage()
    begin
        State.Add('CP');
    end;

    var
        State: Codeunit "QCE State";
}

page 92767 "QCE Card Named"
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
        State.Add('QC ' + Format(CloseAction));
        Result := State.Second();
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

report 92768 "QCE Src Absent"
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

report 92769 "QCE Src Fall"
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

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('QC ' + Format(CloseAction));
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

report 92770 "QCE Src Only"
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

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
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

report 92771 "QCE Src IfExit"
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

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('QC ' + Format(CloseAction));
            if State.First() then
                exit;
            exit(false);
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

report 92772 "QCE Src Literal"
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

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('QC ' + Format(CloseAction));
            if State.First() then
                exit(true);
            exit(false);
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

report 92773 "QCE Src Named"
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
            State.Add('QC ' + Format(CloseAction));
            Result := State.Second();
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

report 92774 "QCE Plain Absent"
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

report 92775 "QCE Plain Fall"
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

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('QC ' + Format(CloseAction));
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

report 92776 "QCE Plain Only"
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

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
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

report 92777 "QCE Plain IfExit"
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

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('QC ' + Format(CloseAction));
            if State.First() then
                exit;
            exit(false);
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

report 92778 "QCE Plain Literal"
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

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('QC ' + Format(CloseAction));
            if State.First() then
                exit(true);
            exit(false);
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

report 92779 "QCE Plain Named"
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
            State.Add('QC ' + Format(CloseAction));
            Result := State.Second();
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
