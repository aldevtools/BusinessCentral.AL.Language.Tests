// Fixtures of ModalCloseHostMatrix.al. One part of kind ListPart or CardPart under test (R) beside a plain ListPart (O) on
// twelve hosts: H1/H2 Card, H3/H4 List, H5/H6 Document, H7/H8 ListPlus, H9/H10 Worksheet, H11/H12 Card with R in the
// FactBoxes area. Odd hosts hold the ListPart, even hosts the CardPart.

table 95396 "LT MXS Row"
{
    DataClassification = SystemMetadata;

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95397 "LT MXS Written"
{
    DataClassification = SystemMetadata;

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

// Kind: P plain, R trigger answers false, V subscriber answers false, TS trigger Error('TRIGERR'), TE trigger Error(''),
// SA / EA subscriber Error('SUBERR') / Error('') after an allowing trigger, SR / ER the same after a refusing trigger.
// SubWrites: the subscriber writes the row and not the trigger, and each message ends with ';'.
codeunit 95396 "LT MXS Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Msgs: Text;
        Kind: Text;
        Snap: Text;
        Cur: Text;
        Left: Dictionary of [Text, Text];
        SubWrites: Boolean;

    procedure Arm(NewKind: Text; NewSubWrites: Boolean)
    var
        Row: Record "LT MXS Row";
        W: Record "LT MXS Written";
    begin
        Trace := '';
        Msgs := '';
        Snap := '';
        Kind := NewKind;
        SubWrites := NewSubWrites;
        W.DeleteAll();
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
        Msgs += '[' + What + ']';
        if SubWrites then
            Msgs += ';';
    end;

    local procedure Write()
    var
        W: Record "LT MXS Written";
    begin
        W.Id := W.Count() + 1;
        W.Insert();
    end;

    procedure Trig(): Boolean
    begin
        Mark('R.t');
        if not SubWrites then
            Write();
        case Kind of
            'TS':
                Error('TRIGERR');
            'TE':
                Error('');
        end;
        exit(not (Kind in ['R', 'SR', 'ER']));
    end;

    procedure Sub(var AllowClose: Boolean)
    begin
        Mark('R.s');
        if SubWrites then
            Write();
        case Kind of
            'SA', 'SR':
                Error('SUBERR');
            'EA', 'ER':
                Error('');
            'V':
                AllowClose := false;
        end;
    end;

    // Called inside asserterror: keeps what the close left, before the error rolls the write back.
    procedure Back()
    var
        W: Record "LT MXS Written";
    begin
        Snap := StrSubstNo('back err=%1 code=%2 w=%3', GetLastErrorText(), GetLastErrorCode(), W.Count());
        Error('RETURNED');
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('trace=%1 msg=%2 [%3] err=%4 code=%5', Trace, Msgs, Snap, GetLastErrorText(), GetLastErrorCode()));
    end;

    procedure StateAndRows(): Text
    var
        W: Record "LT MXS Written";
    begin
        exit(State() + StrSubstNo(' w=%1', W.Count()));
    end;

    // A page left open closes after its test ends: the next test stores what that close left.
    procedure Next(Name: Text)
    begin
        if Cur <> '' then
            Left.Set(Cur, StateAndRows());
        Cur := Name;
    end;

    procedure LeftState(Name: Text): Text
    var
        Result: Text;
    begin
        if Left.Get(Name, Result) then
            exit(Result);
        exit('not stored');
    end;

    // After a close call: the parts allow from here on, and the trace starts again.
    procedure Probe()
    begin
        Kind := 'P';
        Trace := '';
        Msgs := '';
        ClearLastError();
    end;

    procedure ProbeState(): Text
    begin
        exit(StrSubstNo('%1 err=%2', Trace, GetLastErrorText()));
    end;
}

page 95396 "LT MXS LP"
{
    PageType = ListPart;
    SourceTable = "LT MXS Row";
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(A: Action): Boolean
    var
        T: Codeunit "LT MXS Log";
    begin
        exit(T.Trig());
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXS Log";
    begin
        T.Mark('R.c');
    end;
}

page 95397 "LT MXS CP"
{
    PageType = CardPart;
    SourceTable = "LT MXS Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(A: Action): Boolean
    var
        T: Codeunit "LT MXS Log";
    begin
        exit(T.Trig());
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXS Log";
    begin
        T.Mark('R.c');
    end;
}

page 95398 "LT MXS Other"
{
    PageType = ListPart;
    SourceTable = "LT MXS Row";
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(A: Action): Boolean
    var
        T: Codeunit "LT MXS Log";
    begin
        T.Mark('O.t');
        exit(true);
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXS Log";
    begin
        T.Mark('O.c');
    end;
}

codeunit 95397 "LT MXS Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"LT MXS LP", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryCloseLP(var AllowClose: Boolean)
    var
        T: Codeunit "LT MXS Log";
    begin
        T.Sub(AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MXS CP", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryCloseCP(var AllowClose: Boolean)
    var
        T: Codeunit "LT MXS Log";
    begin
        T.Sub(AllowClose);
    end;
}

page 95399 "LT MXS H1"
{
    PageType = Card;
    SourceTable = "LT MXS Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS LP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95458 "LT MXS H2"
{
    PageType = Card;
    SourceTable = "LT MXS Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS CP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95459 "LT MXS H3"
{
    PageType = List;
    SourceTable = "LT MXS Row";
    layout { area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS LP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95460 "LT MXS H4"
{
    PageType = List;
    SourceTable = "LT MXS Row";
    layout { area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS CP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95461 "LT MXS H5"
{
    PageType = Document;
    SourceTable = "LT MXS Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS LP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95462 "LT MXS H6"
{
    PageType = Document;
    SourceTable = "LT MXS Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS CP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95463 "LT MXS H7"
{
    PageType = ListPlus;
    SourceTable = "LT MXS Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS LP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95464 "LT MXS H8"
{
    PageType = ListPlus;
    SourceTable = "LT MXS Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS CP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95465 "LT MXS H9"
{
    PageType = Worksheet;
    SourceTable = "LT MXS Row";
    layout { area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS LP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95466 "LT MXS H10"
{
    PageType = Worksheet;
    SourceTable = "LT MXS Row";
    layout { area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS CP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95467 "LT MXS H11"
{
    PageType = Card;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS LP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95468 "LT MXS H12"
{
    PageType = Card;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS CP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}
