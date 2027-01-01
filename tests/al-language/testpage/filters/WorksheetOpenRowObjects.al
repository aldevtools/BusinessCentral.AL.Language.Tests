// Fixtures of codeunit "XA R4O Tests" (WorksheetOpenRowTests.al).

table 87875 "XA R4O Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Second; Grp, Id) { }
    }
}

codeunit 87875 "XA R4O Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        if StrLen(Entries) < 900 then
            Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

codeunit 87876 "XA R4O State"
{
    // Ids are 10, 20, .. N*10. Grp sorts the last row first.
    procedure Fill(var Row: Record "XA R4O Row"; N: Integer)
    var
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to N do begin
            Row.Init();
            Row.Id := I * 10;
            Row.Grp := (I mod N) + 1;
            Row.Insert();
        end;
    end;

    procedure Apply(var Row: Record "XA R4O Row"; Pre: Text; N: Integer)
    var
        Mid: Integer;
    begin
        Mid := ((N + 1) div 2) * 10;
        case Pre of
            'setkey':
                Row.SetCurrentKey(Grp);
            'ascfalse':
                Row.Ascending(false);
            'filter':
                Row.SetRange(Id, 20, N * 10);
            'blank':
                begin
                    Row.Init();
                    Row.Id := 0;
                end;
            'keyonly':
                begin
                    Row.Init();
                    Row.Id := Mid;
                    Row.Grp := 0;
                end;
            'gone':
                begin
                    Row.Get(Mid);
                    Row.Delete();
                end;
        end;
    end;
}

page 87875 "XA R4O T None"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    SourceTableTemporary = true;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        PageVar: Text;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        State.Fill(Rec, N);
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}

page 87876 "XA R4O T Asc"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Id) order(ascending);
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        PageVar: Text;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        State.Fill(Rec, N);
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}

page 87877 "XA R4O T Desc"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Id) order(descending);
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        PageVar: Text;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        State.Fill(Rec, N);
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}

page 87878 "XA R4O T Grp"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Grp);
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        PageVar: Text;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        State.Fill(Rec, N);
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}

page 87879 "XA R4O S None"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        PageVar: Text;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}

page 87880 "XA R4O S Asc"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    SourceTableView = sorting(Id) order(ascending);
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        PageVar: Text;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}

page 87881 "XA R4O S Desc"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    SourceTableView = sorting(Id) order(descending);
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        PageVar: Text;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}

page 87882 "XA R4O S Grp"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    SourceTableView = sorting(Grp);
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        PageVar: Text;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}

page 87883 "XA R4O T Trig"
{
    PageType = Worksheet;
    SourceTable = "XA R4O Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Id) order(descending);
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        Log: Codeunit "XA R4O Log";
        PageVar: Text;

    trigger OnOpenPage()
    begin
        Log.Add('open ' + Format(Rec.Id));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('get ' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('curr ' + Format(Rec.Id));
    end;

    procedure Prep(Pre: Text; N: Integer)
    var
        State: Codeunit "XA R4O State";
    begin
        State.Fill(Rec, N);
        if Pre = 'pagevar' then PageVar := 'x' else State.Apply(Rec, Pre, N);
    end;
}
