// Tables and pages of LT OVN Row Trigger Tests, First Call Tests, New Denied Tests and Test End Tests.

table 91061 "LT OVR Head"
{
    fields { field(1; "No."; Code[10]) { } field(2; Note; Text[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 91062 "LT OVR Line"
{
    fields { field(1; Doc; Code[10]) { } field(2; LineNo; Integer) { } field(3; T; Text[2]) { } }
    keys { key(PK; Doc, LineNo) { Clustered = true; } }
}

page 91061 "LT OVR Lines"
{
    PageType = ListPart;
    SourceTable = "LT OVR Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(G) { field(LineNo; Rec.LineNo) { ApplicationArea = All; } field(T; Rec.T) { ApplicationArea = All; } } } }
}

page 91062 "LT OVR TmpLines"
{
    PageType = ListPart;
    SourceTable = "LT OVR Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    layout { area(Content) { repeater(G) { field(LineNo; Rec.LineNo) { ApplicationArea = All; } field(T; Rec.T) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 3 do begin
            Rec.Doc := 'H1';
            Rec.LineNo := N;
            Rec.T := 't' + Format(N);
            Rec.Insert();
        end;
    end;
}

page 91063 "LT OVR VarPart"
{
    PageType = CardPart;
    ApplicationArea = All;
    layout { area(Content) { field(LineNo; V) { ApplicationArea = All; } field(T; W) { ApplicationArea = All; } } }

    var
        V: Integer;
        W: Text[2];
}

page 91064 "LT OVR Pass"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        exit(Rec.Next(Steps));
    end;
}

page 91065 "LT OVR EndN"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        exit(0);
    end;
}

page 91066 "LT OVR EndP"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        if Steps < 0 then
            exit(0);
        exit(Rec.Next(Steps));
    end;
}

page 91067 "LT OVR EndF"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find('-'));
    end;
}

page 91068 "LT OVR Buf1"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 1 do begin
            Buf."No." := 'H' + Format(N);
            Buf.Note := 'b' + Format(N);
            Buf.Insert();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Buf.Copy(Rec);
        if not Buf.Find(Which) then
            exit(false);
        Rec := Buf;
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        Buf.Copy(Rec);
        N := Buf.Next(Steps);
        if N <> 0 then
            Rec := Buf;
        exit(N);
    end;

    var
        Buf: Record "LT OVR Head" temporary;
}

page 91069 "LT OVR Buf2"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 2 do begin
            Buf."No." := 'H' + Format(N);
            Buf.Note := 'b' + Format(N);
            Buf.Insert();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Buf.Copy(Rec);
        if not Buf.Find(Which) then
            exit(false);
        Rec := Buf;
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        Buf.Copy(Rec);
        N := Buf.Next(Steps);
        if N <> 0 then
            Rec := Buf;
        exit(N);
    end;

    var
        Buf: Record "LT OVR Head" temporary;
}

page 91070 "LT OVR BufM"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 3 do begin
            Buf."No." := 'H' + Format(N);
            Buf.Note := 'b' + Format(N);
            Buf.Insert();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Buf.Copy(Rec);
        if not Buf.Find(Which) then
            exit(false);
        Rec := Buf;
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        Buf.Copy(Rec);
        N := Buf.Next(Steps);
        if N <> 0 then
            Rec := Buf;
        exit(N);
    end;

    var
        Buf: Record "LT OVR Head" temporary;
}

page 91071 "LT OVR Skip"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        C.Copy(Rec);
        for I := 1 to Abs(Steps) do begin
            if Abs(C.Next(2 * Steps div Abs(Steps))) <> 2 then
                exit(N);
            Rec := C;
            N += Steps div Abs(Steps);
        end;
        exit(N);
    end;
}

page 91072 "LT OVR EndNNI"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        exit(0);
    end;
}

page 91073 "LT OVR Buf1NI"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 1 do begin
            Buf."No." := 'H' + Format(N);
            Buf.Note := 'b' + Format(N);
            Buf.Insert();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Buf.Copy(Rec);
        if not Buf.Find(Which) then
            exit(false);
        Rec := Buf;
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        Buf.Copy(Rec);
        N := Buf.Next(Steps);
        if N <> 0 then
            Rec := Buf;
        exit(N);
    end;

    var
        Buf: Record "LT OVR Head" temporary;
}

page 91074 "LT OVR BufMNI"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 3 do begin
            Buf."No." := 'H' + Format(N);
            Buf.Note := 'b' + Format(N);
            Buf.Insert();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Buf.Copy(Rec);
        if not Buf.Find(Which) then
            exit(false);
        Rec := Buf;
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        Buf.Copy(Rec);
        N := Buf.Next(Steps);
        if N <> 0 then
            Rec := Buf;
        exit(N);
    end;

    var
        Buf: Record "LT OVR Head" temporary;
}

page 91075 "LT OVR EndNC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; }  } }

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        exit(0);
    end;
}

page 91076 "LT OVR BufMC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 3 do begin
            Buf."No." := 'H' + Format(N);
            Buf.Note := 'b' + Format(N);
            Buf.Insert();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Buf.Copy(Rec);
        if not Buf.Find(Which) then
            exit(false);
        Rec := Buf;
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        Buf.Copy(Rec);
        N := Buf.Next(Steps);
        if N <> 0 then
            Rec := Buf;
        exit(N);
    end;

    var
        Buf: Record "LT OVR Head" temporary;
}

page 91077 "LT OVR Buf1C"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 1 do begin
            Buf."No." := 'H' + Format(N);
            Buf.Note := 'b' + Format(N);
            Buf.Insert();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Buf.Copy(Rec);
        if not Buf.Find(Which) then
            exit(false);
        Rec := Buf;
        exit(true);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        N: Integer;
        I: Integer;
        C: Record "LT OVR Head";
    begin
        Buf.Copy(Rec);
        N := Buf.Next(Steps);
        if N <> 0 then
            Rec := Buf;
        exit(N);
    end;

    var
        Buf: Record "LT OVR Head" temporary;
}

page 91078 "LT OVR FldL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91079 "LT OVR NoLL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All;  }  } }
}

page 91080 "LT OVR CstL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = const('H1'); }  } }
}

page 91081 "LT OVR FltL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = filter('H1|H2'); }  } }
}

page 91082 "LT OVR TmpPL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR TmpLines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91083 "LT OVR VarL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR VarPart") { ApplicationArea = All;  }  } }
}

page 91084 "LT OVR FldC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91085 "LT OVR NoLC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All;  }  } }
}

page 91086 "LT OVR CstC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = const('H1'); }  } }
}

page 91087 "LT OVR FltC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = filter('H1|H2'); }  } }
}

page 91088 "LT OVR TmpPC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR TmpLines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91089 "LT OVR VarC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR VarPart") { ApplicationArea = All;  }  } }
}

page 91090 "LT OVR FldD"
{
    PageType = Document;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91091 "LT OVR NoLD"
{
    PageType = Document;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All;  }  } }
}

page 91092 "LT OVR FldCD"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91093 "LT OVR NoLCD"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All;  }  } }
}

page 91094 "LT OVR FldSD"
{
    PageType = StandardDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91095 "LT OVR NoLSD"
{
    PageType = StandardDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All;  }  } }
}

page 91096 "LT OVR FldW"
{
    PageType = Worksheet;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91097 "LT OVR NoLW"
{
    PageType = Worksheet;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All;  }  } }
}

page 91098 "LT OVR FldLP"
{
    PageType = ListPlus;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91099 "LT OVR NoLLP"
{
    PageType = ListPlus;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All;  }  } }
}

page 91100 "LT OVR FldNP"
{
    PageType = NavigatePage;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91101 "LT OVR TmpL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    SourceTableTemporary = true;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 3 do begin
            Rec."No." := 'H' + Format(N);
            Rec.Insert();
        end;
        Rec.FindFirst();
    end;
}

page 91102 "LT OVR TmpC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    SourceTableTemporary = true;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }

    trigger OnOpenPage()
    var
        N: Integer;
    begin
        for N := 1 to 3 do begin
            Rec."No." := 'H' + Format(N);
            Rec.Insert();
        end;
        Rec.FindFirst();
    end;
}

page 91113 "LT OVR TwoL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } part(Lines2; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91114 "LT OVR TwoC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } part(Lines2; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91115 "LT OVR TwoD"
{
    PageType = Document;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } part(Lines2; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91116 "LT OVR TwoCD"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } part(Lines2; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91117 "LT OVR TwoSD"
{
    PageType = StandardDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } part(Lines2; "LT OVR Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }  } }
}

page 91118 "LT OVR NIL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }
}

page 91119 "LT OVR NIC"
{
    PageType = Card;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; }  } }
}

page 91120 "LT OVR NID"
{
    PageType = Document;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; }  } }
}

page 91121 "LT OVR NICD"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; }  } }
}

page 91122 "LT OVR NISD"
{
    PageType = StandardDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; }  } }
}

page 91123 "LT OVR NIW"
{
    PageType = Worksheet;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }
}

page 91124 "LT OVR NILP"
{
    PageType = ListPlus;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } }  } }
}

page 91125 "LT OVR NINP"
{
    PageType = NavigatePage;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; }  } }
}

page 91126 "LT OVR NoLNP"
{
    PageType = NavigatePage;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR Lines") { ApplicationArea = All;  } } }
}
