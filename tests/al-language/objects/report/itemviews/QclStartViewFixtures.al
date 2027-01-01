// Reports, tables and log codeunit of QCL Start View Tests.
table 99712 "QCL SV Row"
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

table 99713 "QCL SV Child"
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

codeunit 99725 "QCL SV State"
{
    SingleInstance = true;

    var
        Seen: TextBuilder;
        InitKind: Text;
        Place: Text;
        Veto: Boolean;
        PageFilters: Boolean;

    procedure Start(NewInit: Text; NewPlace: Text; NewVeto: Boolean; NewPageFilters: Boolean)
    begin
        Clear(Seen);
        InitKind := NewInit;
        Place := NewPlace;
        Veto := NewVeto;
        PageFilters := NewPageFilters;
    end;

    procedure Log(Text: Text)
    begin
        Seen.Append(Text + ';');
    end;

    procedure Init(): Text
    begin
        exit(InitKind);
    end;

    procedure IsAt(At: Text): Boolean
    begin
        exit(Place = At);
    end;

    procedure Refuses(): Boolean
    begin
        exit(Veto);
    end;

    procedure FiltersPage(): Boolean
    begin
        exit(PageFilters);
    end;

    procedure Shown(): Text
    begin
        exit(Seen.ToText());
    end;

    procedure Change(var Row: Record "QCL SV Row"; Kind: Text)
    begin
        case Kind of
            'range':
                Row.SetRange("Entry No.", 2, 3);
            'same':
                Row.SetRange(Grp, 2);
            'reset':
                Row.Reset();
            'key':
                Row.SetCurrentKey(Grp);
            'down':
                Row.Ascending(false);
        end;
    end;

    procedure ChangeChild(var Row: Record "QCL SV Child")
    begin
        Row.SetCurrentKey(Grp);
        Row.SetRange("Entry No.", 2);
    end;
}

report 99713 "QCL SV Items"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(A; "QCL SV Row")
        {
            RequestFilterFields = Grp;

            trigger OnPreDataItem()
            begin
                State.Log('A ' + A.GetView(false));
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log(Format(A."Entry No."));
                if State.IsAt('row') then
                    State.ChangeChild(C);
            end;
        }
        dataitem(P; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            dataitem(C; "QCL SV Child")
            {
                RequestFilterFields = Grp;

                trigger OnPreDataItem()
                begin
                    State.Log('C ' + C.GetView(false));
                end;

                trigger OnAfterGetRecord()
                begin
                    State.Log('c' + Format(C."Entry No."));
                    if State.IsAt('own') then
                        State.ChangeChild(C);
                    if State.IsAt('ownreset') then
                        C.Reset();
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

    trigger OnPreReport()
    begin
        if State.IsAt('pre') then begin
            State.Change(A, 'key');
            State.Change(A, 'range');
            State.ChangeChild(C);
        end;
        if State.IsAt('prereset') then begin
            A.Reset();
            C.Reset();
        end;
    end;

    trigger OnPostReport()
    begin
        State.Log('post A ' + A.GetView(false));
    end;

    procedure Change(Kind: Text)
    begin
        State.Change(A, Kind);
    end;

    var
        State: Codeunit "QCL SV State";
        Note: Text;
}

report 99714 "QCL SV Save"
{
    UsageCategory = None;

    dataset
    {
        dataitem(A; "QCL SV Row")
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
    }

    trigger OnInitReport()
    begin
        State.Change(A, State.Init());
    end;

    trigger OnPostReport()
    begin
        State.Log('post A ' + A.GetView(false));
    end;

    procedure Change(Kind: Text)
    begin
        State.Change(A, Kind);
    end;

    var
        State: Codeunit "QCL SV State";
}
