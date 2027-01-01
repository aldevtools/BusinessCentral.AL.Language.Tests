// Fixtures of codeunit "XA R5K Tests" (WorksheetAssignedKeyTests.al).

table 89982 "XA R5K Key"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
        field(3; Grp; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByFlag; Flag, Id) { }
        key(ByGrp; Grp, Id) { }
    }
}

codeunit 89982 "XA R5K Prep"
{
    // Flag true: 10 20 40 60 90. Grp: 10:5 20:2 30:8 40:5 50:9 60:6 70:4 80:9 90:5.
    procedure Fill(var K: Record "XA R5K Key")
    var
        I: Integer;
    begin
        K.DeleteAll();
        for I := 1 to 9 do begin
            K.Init();
            K.Id := I * 10;
            K.Flag := I in [1, 2, 4, 6, 9];
            case I of
                1, 4, 9:
                    K.Grp := 5;
                2:
                    K.Grp := 2;
                3:
                    K.Grp := 8;
                6:
                    K.Grp := 6;
                7:
                    K.Grp := 4;
                else
                    K.Grp := 9;
            end;
            K.Insert();
        end;
    end;

    procedure Seed()
    var
        K: Record "XA R5K Key";
    begin
        Fill(K);
    end;
}

page 89982 "XA R5K S BoolAsc"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    InsertAllowed = false;
    SourceTableView = sorting(Flag, Id) order(ascending) where(Id = filter(20 .. 30 | 60 .. 70));
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89983 "XA R5K S BoolDesc"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    InsertAllowed = false;
    SourceTableView = sorting(Flag, Id) order(descending) where(Id = filter(20 .. 30 | 60 .. 70));
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89984 "XA R5K S IntAsc"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    InsertAllowed = false;
    SourceTableView = sorting(Grp, Id) order(ascending) where(Id = filter(20 .. 30 | 60 .. 70));
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89985 "XA R5K S IntDesc"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    InsertAllowed = false;
    SourceTableView = sorting(Grp, Id) order(descending) where(Id = filter(20 .. 30 | 60 .. 70));
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89986 "XA R5K T BoolAsc"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    SourceTableTemporary = true;
    InsertAllowed = false;
    SourceTableView = sorting(Flag, Id) order(ascending) where(Id = filter(20 .. 30 | 60 .. 70));
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Fill()
    var
        P: Codeunit "XA R5K Prep";
    begin
        P.Fill(Rec);
    end;

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89987 "XA R5K T BoolDesc"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    SourceTableTemporary = true;
    InsertAllowed = false;
    SourceTableView = sorting(Flag, Id) order(descending) where(Id = filter(20 .. 30 | 60 .. 70));
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Fill()
    var
        P: Codeunit "XA R5K Prep";
    begin
        P.Fill(Rec);
    end;

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89988 "XA R5K T IntAsc"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    SourceTableTemporary = true;
    InsertAllowed = false;
    SourceTableView = sorting(Grp, Id) order(ascending) where(Id = filter(20 .. 30 | 60 .. 70));
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Fill()
    var
        P: Codeunit "XA R5K Prep";
    begin
        P.Fill(Rec);
    end;

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89989 "XA R5K T IntDesc"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    SourceTableTemporary = true;
    InsertAllowed = false;
    SourceTableView = sorting(Grp, Id) order(descending) where(Id = filter(20 .. 30 | 60 .. 70));
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Fill()
    var
        P: Codeunit "XA R5K Prep";
    begin
        P.Fill(Rec);
    end;

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89990 "XA R5K S Code"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure View(S: Text; D: Boolean)
    begin
        if S = 'B' then
            Rec.SetCurrentKey(Flag, Id)
        else
            Rec.SetCurrentKey(Grp, Id);
        Rec.Ascending(not D);
        Rec.SetFilter(Id, '20..30|60..70');
    end;

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}

page 89991 "XA R5K T Code"
{
    PageType = Worksheet;
    SourceTable = "XA R5K Key";
    SourceTableTemporary = true;
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    procedure Fill()
    var
        P: Codeunit "XA R5K Prep";
    begin
        P.Fill(Rec);
    end;

    procedure View(S: Text; D: Boolean)
    begin
        if S = 'B' then
            Rec.SetCurrentKey(Flag, Id)
        else
            Rec.SetCurrentKey(Grp, Id);
        Rec.Ascending(not D);
        Rec.SetFilter(Id, '20..30|60..70');
    end;

    procedure Assign(N: Integer)
    begin
        Rec.Init();
        Rec.Id := N;
    end;
}
