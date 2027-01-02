// The parts and hosts of codeunit "PGR Provider Allowed Tests": temporary ListParts that do not write
// Editable = false but set InsertAllowed, ModifyAllowed and DeleteAllowed to false, all three or one.
page 94103 "PGR Temp None"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    SourceTableTemporary = true;
    InsertAllowed = false;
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

page 94104 "PGR Temp No Insert"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    SourceTableTemporary = true;
    InsertAllowed = false;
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

page 94105 "PGR Temp No Modify"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    SourceTableTemporary = true;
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

page 94106 "PGR Temp No Delete"
{
    PageType = ListPart;
    SourceTable = "PGR Detail";
    SourceTableTemporary = true;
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

page 94107 "PGR Host None"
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
            part(Det; "PGR Temp None")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94108 "PGR Host No Insert"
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
            part(Det; "PGR Temp No Insert")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94109 "PGR Host No Modify"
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
            part(Det; "PGR Temp No Modify")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}

page 94110 "PGR Host No Delete"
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
            part(Det; "PGR Temp No Delete")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Int Ref" = field("Line No."), "Code Ref" = field("Code Key"), "Guid Ref" = field("Guid Key");
            }
        }
    }
}
