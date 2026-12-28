// Objects of codeunits 87018 and 87019 (ModalPartRaise.al): a host with a part whose OnQueryClosePageEvent subscriber raises.
table 95590 "LT MXE Row"
{
    DataClassification = SystemMetadata;

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95591 "LT MXE Written"
{
    DataClassification = SystemMetadata;

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 95590 "LT MXE Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Msgs: Text;
        Kind: Text;
        Next: Text;
        Snap: Text;
        Refuse: Boolean;
        Once: Boolean;
        Raised: Boolean;

    // NewKind: S = Error('SUBERR'), Q = Confirm, E = Error(''). NewNext: what the modal page handler does after the caught OK.
    procedure Arm(NewKind: Text; NewRefuse: Boolean; NewOnce: Boolean; NewNext: Text)
    var
        Row: Record "LT MXE Row";
        Written: Record "LT MXE Written";
    begin
        Trace := '';
        Msgs := '';
        Snap := '';
        Kind := NewKind;
        Refuse := NewRefuse;
        Once := NewOnce;
        Next := NewNext;
        Raised := false;
        Written.DeleteAll();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
    end;

    procedure Mark(What: Text)
    begin
        Trace += What + '|';
    end;

    procedure Msg(What: Text)
    begin
        Msgs += What + ';';
    end;

    procedure Refuses(): Boolean
    begin
        exit(Refuse);
    end;

    procedure HandlerNext(): Text
    begin
        exit(Next);
    end;

    procedure Subscriber()
    var
        Written: Record "LT MXE Written";
    begin
        Mark('R.s');
        if Once and Raised then
            exit;
        Raised := true;
        Written.Id := Written.Count() + 1;
        Written.Insert();
        case Kind of
            'S':
                Error('SUBERR');
            'Q':
                if Confirm('SUBQ') then;
            'E':
                Error('');
        end;
    end;

    procedure Caught()
    begin
        Mark('caught(' + GetLastErrorCode() + ',' + CopyStr(GetLastErrorText(), 1, 40) + ')');
    end;

    // The call came back: keep what is seen here, before the asserterror around it takes the writes away.
    procedure Back()
    var
        Written: Record "LT MXE Written";
    begin
        Snap := StrSubstNo('back err=%1 code=%2 w=%3', GetLastErrorText(), GetLastErrorCode(), Written.Count());
        Error('RETURNED');
    end;

    procedure Result(): Text
    var
        Written: Record "LT MXE Written";
    begin
        exit(StrSubstNo('RES trace=%1 msg=%2 [%3] err=%4 code=%5 w=%6', Trace, Msgs, Snap, GetLastErrorText(), GetLastErrorCode(), Written.Count()));
    end;
}

page 95590 "LT MXE LP"
{
    PageType = ListPart;
    SourceTable = "LT MXE Row";

    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('R.t');
        exit(not Log.Refuses());
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('R.c');
    end;
}

page 95591 "LT MXE CP"
{
    PageType = CardPart;
    SourceTable = "LT MXE Row";

    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('R.t');
        exit(not Log.Refuses());
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('R.c');
    end;
}

page 95592 "LT MXE Other"
{
    PageType = ListPart;
    SourceTable = "LT MXE Row";

    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('O.t');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('O.c');
    end;
}

codeunit 95591 "LT MXE Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"LT MXE LP", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQueryCloseListPart(var AllowClose: Boolean)
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Subscriber();
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MXE CP", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQueryCloseCardPart(var AllowClose: Boolean)
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Subscriber();
    end;
}

page 95593 "LT MXE Card"
{
    PageType = Card;
    SourceTable = "LT MXE Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            part(O; "LT MXE Other") { ApplicationArea = All; }
            part(R; "LT MXE LP") { ApplicationArea = All; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('H.t(' + Format(CloseAction, 0, 9) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('H.c');
    end;
}

page 95594 "LT MXE Card CP"
{
    PageType = Card;
    SourceTable = "LT MXE Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            part(O; "LT MXE Other") { ApplicationArea = All; }
            part(R; "LT MXE CP") { ApplicationArea = All; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('H.t(' + Format(CloseAction, 0, 9) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('H.c');
    end;
}

page 95595 "LT MXE Card FB"
{
    PageType = Card;
    SourceTable = "LT MXE Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            part(O; "LT MXE Other") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(R; "LT MXE LP") { ApplicationArea = All; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('H.t(' + Format(CloseAction, 0, 9) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('H.c');
    end;
}

page 95596 "LT MXE List"
{
    PageType = List;
    SourceTable = "LT MXE Row";

    layout
    {
        area(Content)
        {
            repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } }
            part(O; "LT MXE Other") { ApplicationArea = All; }
            part(R; "LT MXE LP") { ApplicationArea = All; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('H.t(' + Format(CloseAction, 0, 9) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT MXE Log";
    begin
        Log.Mark('H.c');
    end;
}
