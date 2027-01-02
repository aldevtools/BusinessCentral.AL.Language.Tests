// Facts: a Page variable that has not run is given SetTableView and SetRecord; what the page's own procedure and GetRecord then
// read, per page type, source (table, temporary, SourceTableView), OnInit and kind of record, for a first and a second SetRecord.
// A step string is run letter by letter: V W U SetTableView(Grp = 1) (W: of a temporary variable, U: of a variable that holds
// row A); A B C P T O SetRecord (row A, row B, B with its FlowField and Blob calculated, B loaded in part, a temporary record, a
// record of another table); N a page procedure that writes Name; D a page procedure that reads Rec, L one that reads the Blob;
// G GetRecord. A value is No/Name/Grp/Cnt[filters]; g= is the record GetRecord filled.
// Measured on BC 28.5 and 29.0; 27.5 is checked by the corpus CI matrix. On BC 29.0 the record of another table has no field
// at the position of the FlowField Cnt: after SetRecord(other), D and GetRecord raise instead of reading Cnt = 0 (the single
// fields are in PageVarSetRecordPositions.al).
table 61954 "LT PVK Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Integer) { }
        field(4; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("LT PVK Row"); }
        field(5; Pic; Blob) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 61955 "LT PVK Other"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 62107 "LT PVK Show"
{
    procedure Row(var R: Record "LT PVK Row"; X: Code[20]): Text
    begin
        exit(StrSubstNo('%1/%2/%3/%4[%5]%6 ', R."No.", R.Name, R.Grp, R.Cnt, R.GetFilters(), X));
    end;

    procedure Pic(var R: Record "LT PVK Row"): Text
    begin
        exit(StrSubstNo('%1 pic=%2 ', R."No.", Format(R.Pic.HasValue(), 0, 9)));
    end;
}

page 62285 "LT PVK Card"
{
    PageType = Card;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62286 "LT PVK List"
{
    PageType = List;
    SourceTable = "LT PVK Row";
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62287 "LT PVK Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT PVK Row";
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62288 "LT PVK Document"
{
    PageType = Document;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62289 "LT PVK ListPart"
{
    PageType = ListPart;
    SourceTable = "LT PVK Row";
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62290 "LT PVK CardPart"
{
    PageType = CardPart;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62291 "LT PVK StandardDialog"
{
    PageType = StandardDialog;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62292 "LT PVK ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62293 "LT PVK NavigatePage"
{
    PageType = NavigatePage;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62294 "LT PVK ConfirmationDialog"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62295 "LT PVK HeadlinePart"
{
    PageType = HeadlinePart;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62276 "LT PVK Temp Card"
{
    PageType = Card;
    SourceTable = "LT PVK Row";
    SourceTableTemporary = true;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62277 "LT PVK Temp List"
{
    PageType = List;
    SourceTable = "LT PVK Row";
    SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62278 "LT PVK Init Name"
{
    PageType = Card;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    trigger OnInit() begin Rec.Name := 'init'; Rec.Grp := 9; end;
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62279 "LT PVK Init Filter"
{
    PageType = Card;
    SourceTable = "LT PVK Row";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }
    trigger OnInit() begin Rec.SetRange(Name, 'first', 'second'); end;
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62280 "LT PVK Init Get"
{
    PageType = List;
    SourceTable = "LT PVK Row";
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } } }
    trigger OnInit() begin Rec.Get('A'); end;
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62281 "LT PVK Temp Init Insert"
{
    PageType = List;
    SourceTable = "LT PVK Row";
    SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } } }
    trigger OnInit() begin Rec."No." := 'I'; Rec.Name := 'init'; Rec.Insert(); end;
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

page 62282 "LT PVK Source View"
{
    PageType = List;
    SourceTable = "LT PVK Row";
    SourceTableView = where("No." = filter('A' .. 'C'));
    layout { area(Content) { repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } } } }
    procedure D(): Text begin exit(S.Row(Rec, xRec."No.")); end;
    procedure L(): Text begin exit(S.Pic(Rec)); end;
    procedure N() begin Rec.Name := 'w'; end;
    var S: Codeunit "LT PVK Show";
}

codeunit 62108 "LT PVK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        R: Record "LT PVK Row";
        F: Record "LT PVK Row";
        G: Record "LT PVK Row";
        Tmp: Record "LT PVK Row" temporary;
        Oth: Record "LT PVK Other";
        S: Codeunit "LT PVK Show";

    local procedure Init()
    var
        Os: OutStream;
    begin
        R.Reset();
        R.DeleteAll();
        Clear(R);
        R."No." := 'A';
        R.Name := 'first';
        R.Grp := 1;
        R.Insert();
        R."No." := 'B';
        R.Name := 'second';
        R.Grp := 2;
        R.Pic.CreateOutStream(Os);
        Os.WriteText('x');
        R.Insert();
        Commit();
        Clear(R);
        F.Reset();
        Clear(F);
        F.SetRange(Grp, 1);
        G.Reset();
        Clear(G);
        Tmp.Reset();
        Tmp.DeleteAll();
        Tmp."No." := 'T';
        Tmp.Name := 'temp';
        Tmp.Grp := 7;
        Tmp.Insert();
        Oth."No." := 'O';
        Oth.Name := 'other';
    end;

    local procedure Load(C: Char)
    begin
        case C of
            'U':
                F.Get('A');
            'A':
                begin
                    R.Reset();
                    R.Get('A');
                end;
            'B':
                begin
                    R.Reset();
                    R.Get('B');
                end;
            'C':
                begin
                    R.Reset();
                    R.Get('B');
                    R.CalcFields(Cnt, Pic);
                end;
            'P':
                begin
                    R.Reset();
                    R.SetLoadFields(Name);
                    R.Get('B');
                end;
        end;
    end;

    local procedure Got(): Text
    begin
        exit('g=' + S.Row(G, ''));
    end;

    [TryFunction]
    local procedure Card(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Card";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure List(Steps: Text; var O: Text)
    var
        P: Page "LT PVK List";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure Worksheet(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Worksheet";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure Document(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Document";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure ListPart(Steps: Text; var O: Text)
    var
        P: Page "LT PVK ListPart";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure CardPart(Steps: Text; var O: Text)
    var
        P: Page "LT PVK CardPart";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure StandardDialog(Steps: Text; var O: Text)
    var
        P: Page "LT PVK StandardDialog";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure ListPlus(Steps: Text; var O: Text)
    var
        P: Page "LT PVK ListPlus";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure NavigatePage(Steps: Text; var O: Text)
    var
        P: Page "LT PVK NavigatePage";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure ConfirmationDialog(Steps: Text; var O: Text)
    var
        P: Page "LT PVK ConfirmationDialog";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure HeadlinePart(Steps: Text; var O: Text)
    var
        P: Page "LT PVK HeadlinePart";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure TempCard(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Temp Card";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure TempList(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Temp List";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure InitName(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Init Name";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure InitFilter(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Init Filter";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure InitGet(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Init Get";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure TempInitInsert(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Temp Init Insert";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    [TryFunction]
    local procedure SourceView(Steps: Text; var O: Text)
    var
        P: Page "LT PVK Source View";
        I: Integer;
    begin
        for I := 1 to StrLen(Steps) do begin
            Load(Steps[I]);
            case Steps[I] of
                'V', 'U': P.SetTableView(F);
                'W': P.SetTableView(Tmp);
                'A', 'B', 'C', 'P': P.SetRecord(R);
                'T': P.SetRecord(Tmp);
                'O': P.SetRecord(Oth);
                'N': P.N();
                'D': O += P.D();
                'L': O += P.L();
                'G': begin P.GetRecord(G); O += Got(); end;
            end;
        end;
    end;

    local procedure Cell(Kind: Text; Steps: Text): Text
    var
        O: Text;
        Ok: Boolean;
    begin
        Init();
        ClearLastError();
        case Kind of
            'Card': Ok := Card(Steps, O);
            'List': Ok := List(Steps, O);
            'Worksheet': Ok := Worksheet(Steps, O);
            'Document': Ok := Document(Steps, O);
            'ListPart': Ok := ListPart(Steps, O);
            'CardPart': Ok := CardPart(Steps, O);
            'StandardDialog': Ok := StandardDialog(Steps, O);
            'ListPlus': Ok := ListPlus(Steps, O);
            'NavigatePage': Ok := NavigatePage(Steps, O);
            'ConfirmationDialog': Ok := ConfirmationDialog(Steps, O);
            'HeadlinePart': Ok := HeadlinePart(Steps, O);
            'TempCard': Ok := TempCard(Steps, O);
            'TempList': Ok := TempList(Steps, O);
            'InitName': Ok := InitName(Steps, O);
            'InitFilter': Ok := InitFilter(Steps, O);
            'InitGet': Ok := InitGet(Steps, O);
            'TempInitInsert': Ok := TempInitInsert(Steps, O);
            'SourceView': Ok := SourceView(Steps, O);
        end;
        if not Ok then
            O += '!' + GetLastErrorText();
        exit(O.Trim());
    end;

    local procedure Check(Kind: Text; Steps: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cell(Kind, Steps), Kind + ' steps ' + Steps);
    end;

    // OwnFilter: the filter OnInit set on Rec, which stays while no SetTableView replaced it.
    local procedure TakesRecordWithoutFilteredView(Kind: Text; OwnFilter: Text)
    begin
        Check(Kind, 'BD', 'B/second/2/0[' + OwnFilter + ']');
        Check(Kind, 'BG', 'g=B/second/2/0[]');
        Check(Kind, 'WBD', 'B/second/2/0[]');
        Check(Kind, 'WBG', 'g=B/second/2/0[]');
        Check(Kind, 'BTD', 'T/temp/7/0[' + OwnFilter + ']');
        Check(Kind, 'BTG', 'g=T/temp/7/0[]');
    end;

    // OwnRow: what Rec holds after SetTableView alone.
    local procedure ViewAlone(Kind: Text; OwnRow: Text)
    begin
        Check(Kind, 'VD', OwnRow + '[Grp: 1]');
        Check(Kind, 'VG', 'g=' + OwnRow + '[]');
    end;

    local procedure ViewThenSetRecord(Kind: Text)
    begin
        Check(Kind, 'VBD', 'B/second/2/0[Grp: 1]');
        Check(Kind, 'VBG', 'g=B/second/2/0[]');
        Check(Kind, 'UBD', 'B/second/2/0[Grp: 1]');
        Check(Kind, 'UBG', 'g=B/second/2/0[]');
        Check(Kind, 'VTD', 'T/temp/7/0[Grp: 1]');
        Check(Kind, 'VTG', 'g=T/temp/7/0[]');
        Check(Kind, 'VTBD', 'B/second/2/0[Grp: 1]');
        Check(Kind, 'VTBG', 'g=B/second/2/0[]');
        Check(Kind, 'VBTD', 'T/temp/7/0[Grp: 1]');
        Check(Kind, 'VBTG', 'g=T/temp/7/0[]');
        Check(Kind, 'VBAD', 'A/first/1/0[Grp: 1]');
        Check(Kind, 'VBAG', 'g=A/first/1/0[]');
        Check(Kind, 'VBTAD', 'A/first/1/0[Grp: 1]');
        Check(Kind, 'VBTAG', 'g=A/first/1/0[]');
    end;

    local procedure PageWriteAfterSetRecord(Kind: Text)
    begin
        Check(Kind, 'VBND', 'B/w/2/0[Grp: 1]');
        Check(Kind, 'VBNG', 'g=B/w/2/0[]');
        Check(Kind, 'VBNAD', 'A/first/1/0[Grp: 1]');
        Check(Kind, 'VBNAG', 'g=A/first/1/0[]');
        Check(Kind, 'VBNTD', 'T/temp/7/0[Grp: 1]');
        Check(Kind, 'VBNTG', 'g=T/temp/7/0[]');
    end;

    local procedure CalculatedPartialAndBlob(Kind: Text)
    begin
        Check(Kind, 'VCD', 'B/second/2/2[Grp: 1]');
        Check(Kind, 'VCG', 'g=B/second/2/2[]');
        Check(Kind, 'VCL', 'B pic=true');
        Check(Kind, 'VBL', 'B pic=true');
        Check(Kind, 'VBCD', 'B/second/2/2[Grp: 1]');
        Check(Kind, 'VBCG', 'g=B/second/2/2[]');
        Check(Kind, 'VPD', 'B/second/2/0[Grp: 1]');
        Check(Kind, 'VPG', 'g=B/second/2/0[]');
    end;

    local procedure OtherTableRecord(Kind: Text; OwnFilter: Text)
    begin
        Check(Kind, 'OD', OtherRead('O/other/0/0[' + OwnFilter + ']'));
        Check(Kind, 'OG', OtherRead('g=O/other/0/0[]'));
        Check(Kind, 'VOD', OtherRead('O/other/0/0[Grp: 1]'));
        Check(Kind, 'VOG', OtherRead('g=O/other/0/0[]'));
        Check(Kind, 'VBOD', OtherRead('O/other/0/0[Grp: 1]'));
        Check(Kind, 'VBOG', OtherRead('g=O/other/0/0[]'));
        Check(Kind, 'VBOBD', 'B/second/2/0[Grp: 1]');
        Check(Kind, 'VBOBG', 'g=B/second/2/0[]');
        Check(Kind, 'VBNOD', OtherRead('O/other/0/0[Grp: 1]'));
    end;

    // What a read of the whole record gives while Rec holds the record of the other table.
    local procedure OtherRead(UpTo28: Text): Text
    begin
#if BC29PLUS
        // BC 29 raises on the FlowField that the other table has no field for.
        exit('!Index was outside the bounds of the array.');
#else
        exit(UpTo28);
#endif
    end;

    [Test] procedure Card_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('Card', ''); end;
    [Test] procedure Card_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('Card', '//0/0'); end;
    [Test] procedure Card_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('Card'); end;
    [Test] procedure Card_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('Card'); end;
    [Test] procedure Card_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('Card'); end;
    [Test] procedure Card_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('Card', ''); end;
    [Test] procedure CardPart_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('CardPart', ''); end;
    [Test] procedure CardPart_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('CardPart', '//0/0'); end;
    [Test] procedure CardPart_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('CardPart'); end;
    [Test] procedure CardPart_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('CardPart'); end;
    [Test] procedure CardPart_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('CardPart'); end;
    [Test] procedure CardPart_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('CardPart', ''); end;
    [Test] procedure ConfirmationDialog_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('ConfirmationDialog', ''); end;
    [Test] procedure ConfirmationDialog_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('ConfirmationDialog', '//0/0'); end;
    [Test] procedure ConfirmationDialog_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('ConfirmationDialog'); end;
    [Test] procedure ConfirmationDialog_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('ConfirmationDialog'); end;
    [Test] procedure ConfirmationDialog_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('ConfirmationDialog'); end;
    [Test] procedure ConfirmationDialog_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('ConfirmationDialog', ''); end;
    [Test] procedure Document_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('Document', ''); end;
    [Test] procedure Document_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('Document', '//0/0'); end;
    [Test] procedure Document_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('Document'); end;
    [Test] procedure Document_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('Document'); end;
    [Test] procedure Document_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('Document'); end;
    [Test] procedure Document_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('Document', ''); end;
    [Test] procedure HeadlinePart_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('HeadlinePart', ''); end;
    [Test] procedure HeadlinePart_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('HeadlinePart', '//0/0'); end;
    [Test] procedure HeadlinePart_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('HeadlinePart'); end;
    [Test] procedure HeadlinePart_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('HeadlinePart'); end;
    [Test] procedure HeadlinePart_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('HeadlinePart'); end;
    [Test] procedure HeadlinePart_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('HeadlinePart', ''); end;
    [Test] procedure ListPlus_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('ListPlus', ''); end;
    [Test] procedure ListPlus_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('ListPlus', '//0/0'); end;
    [Test] procedure ListPlus_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('ListPlus'); end;
    [Test] procedure ListPlus_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('ListPlus'); end;
    [Test] procedure ListPlus_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('ListPlus'); end;
    [Test] procedure ListPlus_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('ListPlus', ''); end;
    [Test] procedure List_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('List', ''); end;
    [Test] procedure List_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('List', '//0/0'); end;
    [Test] procedure List_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('List'); end;
    [Test] procedure List_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('List'); end;
    [Test] procedure List_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('List'); end;
    [Test] procedure List_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('List', ''); end;
    [Test] procedure ListPart_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('ListPart', ''); end;
    [Test] procedure ListPart_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('ListPart', '//0/0'); end;
    [Test] procedure ListPart_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('ListPart'); end;
    [Test] procedure ListPart_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('ListPart'); end;
    [Test] procedure ListPart_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('ListPart'); end;
    [Test] procedure ListPart_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('ListPart', ''); end;
    [Test] procedure NavigatePage_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('NavigatePage', ''); end;
    [Test] procedure NavigatePage_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('NavigatePage', '//0/0'); end;
    [Test] procedure NavigatePage_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('NavigatePage'); end;
    [Test] procedure NavigatePage_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('NavigatePage'); end;
    [Test] procedure NavigatePage_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('NavigatePage'); end;
    [Test] procedure NavigatePage_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('NavigatePage', ''); end;
    [Test] procedure StandardDialog_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('StandardDialog', ''); end;
    [Test] procedure StandardDialog_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('StandardDialog', '//0/0'); end;
    [Test] procedure StandardDialog_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('StandardDialog'); end;
    [Test] procedure StandardDialog_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('StandardDialog'); end;
    [Test] procedure StandardDialog_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('StandardDialog'); end;
    [Test] procedure StandardDialog_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('StandardDialog', ''); end;
    [Test] procedure Worksheet_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('Worksheet', ''); end;
    [Test] procedure Worksheet_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('Worksheet', '//0/0'); end;
    [Test] procedure Worksheet_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('Worksheet'); end;
    [Test] procedure Worksheet_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('Worksheet'); end;
    [Test] procedure Worksheet_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('Worksheet'); end;
    [Test] procedure Worksheet_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('Worksheet', ''); end;
    [Test] procedure TempCard_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('TempCard', ''); end;
    [Test] procedure TempCard_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('TempCard', '//0/0'); end;
    [Test] procedure TempCard_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('TempCard'); end;
    [Test] procedure TempCard_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('TempCard'); end;
    [Test] procedure TempCard_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('TempCard'); end;
    [Test] procedure TempCard_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('TempCard', ''); end;
    [Test] procedure TempList_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('TempList', ''); end;
    [Test] procedure TempList_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('TempList', '//0/0'); end;
    [Test] procedure TempList_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('TempList'); end;
    [Test] procedure TempList_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('TempList'); end;
    [Test] procedure TempList_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('TempList'); end;
    [Test] procedure TempList_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('TempList', ''); end;
    [Test] procedure InitName_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('InitName', ''); end;
    [Test] procedure InitName_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('InitName', '/init/9/0'); end;
    [Test] procedure InitName_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('InitName'); end;
    [Test] procedure InitName_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('InitName'); end;
    [Test] procedure InitName_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('InitName'); end;
    [Test] procedure InitName_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('InitName', ''); end;
    [Test] procedure InitFilter_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('InitFilter', 'Name: first..second'); end;
    [Test] procedure InitFilter_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('InitFilter', '//0/0'); end;
    [Test] procedure InitFilter_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('InitFilter'); end;
    [Test] procedure InitFilter_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('InitFilter'); end;
    [Test] procedure InitFilter_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('InitFilter'); end;
    [Test] procedure InitFilter_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('InitFilter', 'Name: first..second'); end;
    [Test] procedure InitGet_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('InitGet', ''); end;
    [Test] procedure InitGet_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('InitGet', 'A/first/1/0'); end;
    [Test] procedure InitGet_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('InitGet'); end;
    [Test] procedure InitGet_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('InitGet'); end;
    [Test] procedure InitGet_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('InitGet'); end;
    [Test] procedure InitGet_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('InitGet', ''); end;
    [Test] procedure TempInitInsert_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('TempInitInsert', ''); end;
    [Test] procedure TempInitInsert_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('TempInitInsert', 'I/init/0/0'); end;
    [Test] procedure TempInitInsert_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('TempInitInsert'); end;
    [Test] procedure TempInitInsert_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('TempInitInsert'); end;
    [Test] procedure TempInitInsert_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('TempInitInsert'); end;
    [Test] procedure TempInitInsert_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('TempInitInsert', ''); end;
    [Test] procedure SourceView_SetRecordWithoutFilteredView_TakesRecord() begin TakesRecordWithoutFilteredView('SourceView', ''); end;
    [Test] procedure SourceView_ViewWithoutSetRecord_ShowsOwnRec() begin ViewAlone('SourceView', '//0/0'); end;
    [Test] procedure SourceView_ViewThenSetRecord_KeepsViewFilter() begin ViewThenSetRecord('SourceView'); end;
    [Test] procedure SourceView_PageWriteAfterSetRecord_KeptUntilNextSetRecord() begin PageWriteAfterSetRecord('SourceView'); end;
    [Test] procedure SourceView_CalculatedPartialAndBlobRecord_ValuesTaken() begin CalculatedPartialAndBlob('SourceView'); end;
    [Test] procedure SourceView_SetRecordOfOtherTable_CopiesCodeAndName() begin OtherTableRecord('SourceView', ''); end;
}
