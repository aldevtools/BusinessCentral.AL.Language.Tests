// Objects of the QCX cells: one card page, one request page with a source table and one without, per form of the
// OnQueryClosePage trigger.
table 92760 "QCXRow"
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
codeunit 92761 "QCXState"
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

page 92762 "QCXCard Absent"
{
    PageType = Card;
    SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

page 92763 "QCXCard Fall"
{
    PageType = Card;
    SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

page 92764 "QCXCard Only"
{
    PageType = Card;
    SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

page 92765 "QCXCard IfExit"
{
    PageType = Card;
    SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

page 92766 "QCXCard Literal"
{
    PageType = Card;
    SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

page 92767 "QCXCard Named"
{
    PageType = Card;
    SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

report 96400 "QCXSrc Absent"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

report 96401 "QCXSrc Fall"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

report 96402 "QCXSrc Only"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

report 96403 "QCXSrc IfExit"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

report 96404 "QCXSrc Literal"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

report 96405 "QCXSrc Named"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "QCXRow";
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
        State: Codeunit "QCXState";
}

report 96406 "QCXPlain Absent"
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
        State: Codeunit "QCXState";
        Choice: Text;
}

report 96407 "QCXPlain Fall"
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
        State: Codeunit "QCXState";
        Choice: Text;
}

report 96408 "QCXPlain Only"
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
        State: Codeunit "QCXState";
        Choice: Text;
}

report 96409 "QCXPlain IfExit"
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
        State: Codeunit "QCXState";
        Choice: Text;
}

report 96410 "QCXPlain Literal"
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
        State: Codeunit "QCXState";
        Choice: Text;
}

report 96411 "QCXPlain Named"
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
        State: Codeunit "QCXState";
        Choice: Text;
}
