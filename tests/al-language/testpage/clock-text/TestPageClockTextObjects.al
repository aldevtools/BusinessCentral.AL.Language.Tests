// The objects of "CTX TestPage Clock Text Tests" (TestPageClockText.al): one table with a Time and a DateTime field that log in OnValidate,
// a card on it, a card with page variables, and a host card with a part on the same table. The log is used by that test codeunit only.

table 92340 "CTX Clock"
{
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; T; Time)
        {
            trigger OnValidate()
            var
                Log: Codeunit "CTX Clock Log";
            begin
                Log.Add(Log.Show(T));
            end;
        }
        field(3; DT; DateTime)
        {
            trigger OnValidate()
            var
                Log: Codeunit "CTX Clock Log";
            begin
                Log.Add(Log.ShowDT(DT));
            end;
        }
    }
    keys
    {
        key(PK; "Code") { }
    }
}

codeunit 92341 "CTX Clock Log"
{
    SingleInstance = true;

    var
        Seen: Text;

    procedure Reset()
    begin
        Seen := '';
    end;

    procedure Add(Value: Text)
    begin
        Seen += '[' + Value + ']';
    end;

    procedure Get(): Text
    begin
        exit(Seen);
    end;

    procedure Show(T: Time): Text
    begin
        if T = 0T then
            exit('0T');
        exit(Format(T, 0, '<Hours24,2>:<Minutes,2>:<Seconds,2><Second dec.>'));
    end;

    procedure ShowDT(DT: DateTime): Text
    begin
        if DT = 0DT then
            exit('0DT');
        exit(Format(DT2Date(DT), 0, '<Year4>-<Month,2>-<Day,2>') + ' ' + Show(DT2Time(DT)));
    end;
}

page 92347 "CTX Clock Card"
{
    PageType = Card;
    SourceTable = "CTX Clock";

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(T; Rec.T) { ApplicationArea = All; }
            field(DT; Rec.DT) { ApplicationArea = All; }
        }
    }
}

page 92343 "CTX Clock Vars"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(GT; GT)
            {
                ApplicationArea = All;

                trigger OnValidate()
                var
                    Log: Codeunit "CTX Clock Log";
                begin
                    Log.Add(Log.Show(GT));
                end;
            }
            field(GDT; GDT)
            {
                ApplicationArea = All;

                trigger OnValidate()
                var
                    Log: Codeunit "CTX Clock Log";
                begin
                    Log.Add(Log.ShowDT(GDT));
                end;
            }
        }
    }

    var
        GT: Time;
        GDT: DateTime;
}

page 92344 "CTX Clock Part"
{
    PageType = CardPart;
    SourceTable = "CTX Clock";

    layout
    {
        area(Content)
        {
            field(T; Rec.T) { ApplicationArea = All; }
            field(DT; Rec.DT) { ApplicationArea = All; }
        }
    }
}

page 92345 "CTX Clock Host"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Sub; "CTX Clock Part") { ApplicationArea = All; }
        }
    }
}
