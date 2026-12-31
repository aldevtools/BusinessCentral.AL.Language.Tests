// Objects of PartReadAtCloseAfterLaterValidate.al. The part's triggers and the Card's steps are logged in "PAG CL Log".

codeunit 69147 "PAG CL Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Mode: Integer;
        RowCount: Integer;
        LaterRows: Integer;
        Asks: Boolean;

    procedure Start(NewRows: Integer; NewLaterRows: Integer; NewAsks: Boolean; NewMode: Integer)
    begin
        Entries := '';
        RowCount := NewRows;
        LaterRows := NewLaterRows;
        Asks := NewAsks;
        Mode := NewMode;
    end;

    procedure Later()
    begin
        RowCount := LaterRows;
    end;

    procedure Rows(): Integer
    begin
        exit(RowCount);
    end;

    procedure AsksUpdate(): Boolean
    begin
        exit(Asks);
    end;

    procedure LaterMode(): Integer
    begin
        exit(Mode);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

table 69144 "PAG CL Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 69145 "PAG CL Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Figure; Integer) { }
        field(3; Touched; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 69146 "PAG CL Written"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// The rebuilt part over a temporary table.
page 69149 "PAG CL Part"
{
    PageType = ListPart;
    SourceTable = "PAG CL Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Figure; Rec.Figure) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PAG CL Log";
        Factor: Integer;

    trigger OnAfterGetRecord()
    begin
        Rec.Figure := Factor * 100 + Rec."Line No.";
        Log.Add('R' + Format(Rec."Line No.") + '=' + Format(Rec.Figure));
    end;

    procedure Build(NewFactor: Integer)
    var
        i: Integer;
    begin
        Factor := NewFactor;
        Log.Add('B' + Format(NewFactor));
        Rec.DeleteAll();
        for i := 1 to Log.Rows() do begin
            Rec.Init();
            Rec."Line No." := i;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
        if Log.AsksUpdate() then
            CurrPage.Update(false);
        Log.Add('b');
    end;

    procedure Ask()
    begin
        Log.Add('k');
        CurrPage.Update(false);
    end;

    procedure Touch()
    begin
        Log.Add('t');
    end;

    procedure GoLast()
    begin
        Log.Add('l');
        if Rec.FindLast() then;
    end;

    procedure GoFirst()
    begin
        Log.Add('f');
        if Rec.FindFirst() then;
    end;

    procedure GoNext()
    begin
        Log.Add('n');
        if Rec.Next() = 0 then;
    end;

    procedure Write()
    begin
        Log.Add('w');
        Rec.Touched += 1;
        Rec.Modify();
    end;

    // Modifies the row with the values it is stored with.
    procedure Same()
    begin
        Log.Add('s');
        Rec.Get(Rec."Line No.");
        Rec.Modify();
    end;
}

// The same part over a stored table.
page 69151 "PAG CL Stored Part"
{
    PageType = ListPart;
    SourceTable = "PAG CL Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Figure; Rec.Figure) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PAG CL Log";
        Factor: Integer;

    trigger OnAfterGetRecord()
    begin
        Rec.Figure := Factor * 100 + Rec."Line No.";
        Log.Add('R' + Format(Rec."Line No.") + '=' + Format(Rec.Figure));
    end;

    procedure Build(NewFactor: Integer)
    var
        i: Integer;
    begin
        Factor := NewFactor;
        Log.Add('B' + Format(NewFactor));
        Rec.DeleteAll();
        for i := 1 to Log.Rows() do begin
            Rec.Init();
            Rec."Line No." := i;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
        if Log.AsksUpdate() then
            CurrPage.Update(false);
        Log.Add('b');
    end;

    procedure Ask()
    begin
        Log.Add('k');
        CurrPage.Update(false);
    end;

    procedure Touch()
    begin
        Log.Add('t');
    end;

    procedure GoLast()
    begin
        Log.Add('l');
        if Rec.FindLast() then;
    end;
}

// A second part that never holds a row.
page 69150 "PAG CL Side Part"
{
    PageType = ListPart;
    SourceTable = "PAG CL Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Figure; Rec.Figure) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PAG CL Log";

    procedure Ask()
    begin
        Log.Add('sk');
        CurrPage.Update(false);
    end;

    procedure Touch()
    begin
        Log.Add('st');
    end;
}

page 69152 "PAG CL Card"
{
    PageType = Card;
    SourceTable = "PAG CL Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('v');
                    Log.Later();
                    CurrPage.Lines.Page.Build(Factor);
                    Log.Add('/v');
                end;
            }
            field(Other; Other)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('o');
                    Later();
                    Log.Add('/o');
                end;
            }
            part(Lines; "PAG CL Part") { ApplicationArea = All; }
            part(Side; "PAG CL Side Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoLater)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                    Later();
                    Log.Add('/A');
                end;
            }
        }
    }

    var
        Log: Codeunit "PAG CL Log";
        Factor: Integer;
        Other: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C');
    end;

    local procedure Later()
    var
        Written: Record "PAG CL Written";
        TempWritten: Record "PAG CL Written" temporary;
    begin
        case Log.LaterMode() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
            3:
                CurrPage.SaveRecord();
            4:
                Rec.Modify();
            5:
                begin
                    Rec.Note := 'x';
                    Rec.Modify();
                end;
            6:
                begin
                    Written."Entry No." := 1;
                    Written.Insert();
                end;
            7:
                begin
                    TempWritten."Entry No." := 1;
                    TempWritten.Insert();
                end;
            8:
                CurrPage.Lines.Page.Ask();
            9:
                CurrPage.Side.Page.Ask();
            10:
                CurrPage.Lines.Page.Touch();
            11:
                CurrPage.Side.Page.Touch();
            12:
                CurrPage.Lines.Page.GoLast();
            13:
                CurrPage.Lines.Page.GoFirst();
            14:
                CurrPage.Lines.Page.Write();
            15:
                begin
                    CurrPage.Lines.Page.GoLast();
                    CurrPage.Lines.Page.GoFirst();
                end;
            16:
                begin
                    CurrPage.Lines.Page.GoLast();
                    CurrPage.Update(false);
                end;
            17:
                CurrPage.Lines.Page.Same();
            18:
                CurrPage.Lines.Page.GoNext();
        end;
    end;
}

// The same Card with the part over a stored table.
page 69153 "PAG CL Stored Card"
{
    PageType = Card;
    SourceTable = "PAG CL Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('v');
                    Log.Later();
                    CurrPage.Lines.Page.Build(Factor);
                    Log.Add('/v');
                end;
            }
            field(Other; Other)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('o');
                    Later();
                    Log.Add('/o');
                end;
            }
            part(Lines; "PAG CL Stored Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PAG CL Log";
        Factor: Integer;
        Other: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C');
    end;

    local procedure Later()
    begin
        case Log.LaterMode() of
            1:
                CurrPage.Update(false);
            3:
                CurrPage.SaveRecord();
            4:
                Rec.Modify();
            8:
                CurrPage.Lines.Page.Ask();
            10:
                CurrPage.Lines.Page.Touch();
            12:
                CurrPage.Lines.Page.GoLast();
        end;
    end;
}

// The same controls on a Document.
page 69154 "PAG CL Document"
{
    PageType = Document;
    SourceTable = "PAG CL Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Factor; Factor)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('v');
                    Log.Later();
                    CurrPage.Lines.Page.Build(Factor);
                    Log.Add('/v');
                end;
            }
            field(Other; Other)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('o');
                    Later();
                    Log.Add('/o');
                end;
            }
            part(Lines; "PAG CL Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PAG CL Log";
        Factor: Integer;
        Other: Integer;

    trigger OnOpenPage()
    begin
        Factor := 1;
        CurrPage.Lines.Page.Build(Factor);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C');
    end;

    local procedure Later()
    begin
        case Log.LaterMode() of
            1:
                CurrPage.Update(false);
            3:
                CurrPage.SaveRecord();
            4:
                Rec.Modify();
            8:
                CurrPage.Lines.Page.Ask();
            10:
                CurrPage.Lines.Page.Touch();
            12:
                CurrPage.Lines.Page.GoLast();
        end;
    end;
}
