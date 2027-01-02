// The parts of codeunit "PGR Provider Tests".
page 94076 "PGR Lines RO"
{
    PageType = ListPart;
    SourceTable = "PGR Line";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
}

page 94077 "PGR Lines Edit"
{
    PageType = ListPart;
    SourceTable = "PGR Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
}

// Stored rows, OnFindRecord and OnNextRecord written out.
page 94078 "PGR Det Find"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Info; Rec.Info) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Trig('open', Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Trig('find', Rec);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Trig('next', Rec);
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trig('row', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trig('curr(' + Rec.Info + ')', Rec);
    end;

    var
        Log: Codeunit "PGR Log";

    procedure FromHost()
    begin
        Log.Trig('hostcall(' + Rec.Info + ')', Rec);
    end;
}

// Stored rows, no OnFindRecord.
page 94079 "PGR Det Plain"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Info; Rec.Info) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Trig('open', Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trig('row', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trig('curr(' + Rec.Info + ')', Rec);
    end;

    var
        Log: Codeunit "PGR Log";

    procedure FromHost()
    begin
        Log.Trig('hostcall(' + Rec.Info + ')', Rec);
    end;
}

// A temporary table that OnFindRecord fills from the link filters.
page 94080 "PGR Det Temp"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    SourceTableTemporary = true;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Info; Rec.Info) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Trig('open', Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Log.Trig('find', Rec);
        if not TryFill() then
            Log.Step('fillerr');
        Found := Rec.Find(Which);
        Log.Step('found=' + Format(Found, 0, 9));
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trig('row', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trig('curr(' + Rec.Info + ')', Rec);
    end;

    var
        Log: Codeunit "PGR Log";

    [TryFunction]
    local procedure TryFill()
    var
        OldGroup: Integer;
        IntRef: Integer;
        CodeRef: Code[10];
        GuidRef: Guid;
    begin
        OldGroup := Rec.FilterGroup(4);
        IntRef := Rec.GetRangeMax("Int Ref");
        CodeRef := Rec.GetRangeMax("Code Ref");
        GuidRef := Rec.GetRangeMax("Guid Ref");
        Rec.FilterGroup(OldGroup);
        if Rec.IsEmpty() then begin
            Rec.Init();
            Rec."Entry No." := 100 + IntRef;
            Rec."Int Ref" := IntRef;
            Rec."Code Ref" := CodeRef;
            Rec."Guid Ref" := GuidRef;
            Rec.Info := 'temp' + Format(IntRef);
            if Rec.Insert() then;
        end;
    end;

    procedure FromHost()
    begin
        Log.Trig('hostcall(' + Rec.Info + ')', Rec);
    end;
}

page 94081 "PGR Det Card"
{
    PageType = CardPart;
    SourceTable = "PGR Detail";
    Editable = false;
    layout
    {
        area(Content)
        {
            field(Info; Rec.Info) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Trig('open', Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Trig('find', Rec);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trig('row', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trig('curr(' + Rec.Info + ')', Rec);
    end;

    var
        Log: Codeunit "PGR Log";
}
