// Reports, tables and log codeunit of QCL Start Param Tests.
table 99881 "QCL SP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Grp; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(G; Grp) { }
    }
}

codeunit 99778 "QCL SP State"
{
    SingleInstance = true;

    var
        Seen: TextBuilder;
        InitKind: Text;
        Veto: Boolean;

    procedure Start(NewInit: Text; NewVeto: Boolean)
    begin
        Clear(Seen);
        InitKind := NewInit;
        Veto := NewVeto;
    end;

    procedure Log(Text: Text)
    begin
        Seen.Append(Text + ';');
    end;

    procedure Init(): Text
    begin
        exit(InitKind);
    end;

    procedure Refuses(): Boolean
    begin
        exit(Veto);
    end;

    procedure Shown(): Text
    begin
        exit(Seen.ToText());
    end;

    procedure Change(var Row: Record "QCL SP Row"; Kind: Text)
    begin
        case Kind of
            'range':
                Row.SetRange("Entry No.", 2, 3);
            'reset':
                Row.Reset();
            'key':
                Row.SetCurrentKey(Grp);
        end;
    end;
}

report 99765 "QCL SP Items"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(A; "QCL SP Row")
        {
            RequestFilterFields = Grp;

            trigger OnPreDataItem()
            begin
                State.Log('A ' + A.GetView(false));
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log(Format(A."Entry No."));
            end;
        }
        dataitem(B; "QCL SP Row")
        {
            RequestFilterFields = Grp;

            trigger OnPreDataItem()
            begin
                State.Log('B ' + B.GetView(false));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NoteCtl; Note) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(not State.Refuses());
        end;
    }

    trigger OnInitReport()
    begin
        State.Change(A, State.Init());
    end;

    procedure Change(Kind: Text)
    begin
        State.Change(A, Kind);
    end;

    var
        Note: Text;
        State: Codeunit "QCL SP State";
}

report 99766 "QCL SP Save"
{
    UsageCategory = None;

    dataset
    {
        dataitem(A; "QCL SP Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnPreDataItem()
            begin
                State.Log('A ' + A.GetView(false));
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log(Format(A."Entry No."));
            end;
        }
        dataitem(B; "QCL SP Row")
        {
            column(EntryNoB; "Entry No.") { }

            trigger OnPreDataItem()
            begin
                State.Log('B ' + B.GetView(false));
            end;
        }
    }

    trigger OnInitReport()
    begin
        State.Change(A, State.Init());
    end;

    procedure Change(Kind: Text)
    begin
        State.Change(A, Kind);
    end;

    var
        Note: Text;
        State: Codeunit "QCL SP State";
}

report 99767 "QCL SP Bare"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(A; "QCL SP Row")
        {
            RequestFilterFields = Grp;

            trigger OnPreDataItem()
            begin
                State.Log('A ' + A.GetView(false));
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log(Format(A."Entry No."));
            end;
        }
        dataitem(B; "QCL SP Row")
        {
            RequestFilterFields = Grp;

            trigger OnPreDataItem()
            begin
                State.Log('B ' + B.GetView(false));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NoteCtl; Note) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(not State.Refuses());
        end;
    }

    procedure Change(Kind: Text)
    begin
        State.Change(A, Kind);
    end;

    var
        Note: Text;
        State: Codeunit "QCL SP State";
}
