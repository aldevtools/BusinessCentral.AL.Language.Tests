// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testpage/testpage-view-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none, the pages below log the rows they read; BC versions: 27.5+
//

// local object: its triggers log what the page reads
table 87982 "TP View Shp Day"
{
    fields { field(1; Day; Integer) { } field(2; Note; Text[30]) { } }
    keys { key(PK; Day) { } }
}

// local object: its triggers log what the page reads
codeunit 87982 "TP View Shp Log"
{
    SingleInstance = true;

    var
        Entries: Text;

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

// local object: its triggers log what the page reads
pageextension 87982 "TP View Shp Ext Ext" extends "TP View Shp Ext"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('X' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "TP View Shp Log";
}

// local object: its triggers log what the page reads
page 87982 "TP View Shp Plain"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                trigger OnAction()
                begin
                    Log.Add('act' + Format(Rec.Day));
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "TP View Shp Log";
}

// local object: its triggers log what the page reads
page 87983 "TP View Shp Curr"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Day));
    end;

    var
        Log: Codeunit "TP View Shp Log";
}

// local object: its triggers log what the page reads
page 87984 "TP View Shp Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "TP View Shp Log";
}

// local object: its triggers log what the page reads
page 87985 "TP View Shp Host"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
            part(Lines; "TP View Shp Lines") { SubPageLink = Day = field(Day); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "TP View Shp Log";
}

// local object: its triggers log what the page reads
page 87986 "TP View Shp Ext"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }
}

// local object: its triggers log what the page reads, or it has none
page 87987 "TP View Shp Quiet"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }
}

// local object: its triggers log what the page reads, or it has none
page 87988 "TP View Shp Closes"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C');
    end;

    var
        Log: Codeunit "TP View Shp Log";
}

// local object: its triggers log what the page reads
page 87989 "TP View Shp Fixed"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
    end;

    var
        Log: Codeunit "TP View Shp Log";
}

// local object: its triggers log what the page reads
page 87990 "TP View Shp Errors"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "TP View Shp Day";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
                field(Note; Rec.Note) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day) + Rec.Note);
        if Rec.Note <> '' then
            Error('row %1 does not load', Rec.Day);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q');
    end;

    trigger OnClosePage()
    begin
        Log.Add('C');
    end;

    var
        Log: Codeunit "TP View Shp Log";
}
