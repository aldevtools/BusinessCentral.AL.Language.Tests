// Parts and hosts of codeunit "PGR Provider Link Tests": two of the three Allowed properties false, and
// SubPageLink entries of the const and filter kinds beside, or instead of, the field entries.
// local object: the part properties and the SubPageLink of the hosts are what is under test
page 94111 "PGR Temp No Insert Modify"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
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

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trig('new', Rec);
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
}

page 94112 "PGR Temp No Insert Delete"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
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

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trig('new', Rec);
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
}

page 94113 "PGR Temp No Modify Delete"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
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

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trig('new', Rec);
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
}

page 94114 "PGR Host No Insert Modify"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Temp No Insert Modify")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94115 "PGR Host No Insert Delete"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Temp No Insert Delete")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94116 "PGR Host No Modify Delete"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Temp No Modify Delete")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94117 "PGR Host Const"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Find")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), Kind = const(1);
            }
        }
    }
}

page 94118 "PGR Host Filter"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Find")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), Kind = filter(1 | 2);
            }
        }
    }
}

page 94119 "PGR Host Only Const"
{
    PageType = Document;
    SourceTable = "PGR Header";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PGR Lines RO") { ApplicationArea = All; SubPageLink = "Header No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Det; "PGR Det Find") { ApplicationArea = All; Provider = Lines; SubPageLink = Kind = const(1); }
        }
    }
}
