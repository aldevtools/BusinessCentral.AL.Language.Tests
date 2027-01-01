// Fixtures of codeunit "XA R5T Tests" (WorksheetTextTriggerTests.al).

codeunit 89963 "XA R5T Log"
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

table 89963 "XA R5T Trace"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 89964 "XA R5T Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    var
        Log: Codeunit "XA R5T Log";

    trigger OnInsert()
    begin
        Log.Add('ins');
    end;

    trigger OnModify()
    begin
        Log.Add('mod');
    end;

    trigger OnDelete()
    begin
        Log.Add('del');
    end;
}

table 89965 "XA R5T Line2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 89963 "XA R5T Line2 X" extends "XA R5T Line2"
{
    fields { field(50100; Extra; Integer) { } }

    trigger OnAfterInsert()
    var
        Log: Codeunit "XA R5T Log";
    begin
        Log.Add('xins');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "XA R5T Log";
    begin
        Log.Add('xmod');
    end;
}

codeunit 89964 "XA R5T Prep"
{
    // Six rows, Flag true on 1 and 4.
    procedure Fill(var Line: Record "XA R5T Line")
    var
        I: Integer;
    begin
        Line.DeleteAll();
        for I := 1 to 6 do begin
            Line.Init();
            Line.Id := I;
            Line.Flag := I mod 3 = 1;
            Line.Insert();
        end;
    end;
}

codeunit 89965 "XA R5T Write"
{
    procedure NewRow(N: Integer)
    var
        Tr: Record "XA R5T Trace";
        Ln: Record "XA R5T Line";
        Log: Codeunit "XA R5T Log";
    begin
        Log.Add('new n=' + Format(N));
        Tr.Id := Tr.Count() + 1;
        Tr.Insert();
        Ln.Id := 500 + Tr.Id;
        Ln.Insert();
    end;
}

page 89963 "XA R5T S NewIns"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }

    trigger OnNewRecord(B: Boolean)
    var
        W: Codeunit "XA R5T Write";
    begin
        W.NewRow(Rec.Count());
        Rec.Id := 900;
    end;
}

page 89964 "XA R5T S NewNo"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }

    trigger OnNewRecord(B: Boolean)
    var
        W: Codeunit "XA R5T Write";
    begin
        W.NewRow(Rec.Count());
        Rec.Id := 900;
    end;
}

page 89965 "XA R5T T NewIns"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    SourceTableTemporary = true;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }

    trigger OnNewRecord(B: Boolean)
    var
        W: Codeunit "XA R5T Write";
        Own: Record "XA R5T Line" temporary;
    begin
        W.NewRow(Rec.Count());
        Own.Copy(Rec, true);
        Own.Init();
        Own.Id := 700 + Own.Count();
        Own.Insert();
        Rec.Id := 900;
    end;

    procedure Fill(E: Boolean)
    var
        P: Codeunit "XA R5T Prep";
    begin
        P.Fill(Rec);
        if E then
            Rec.DeleteAll();
    end;
}

page 89966 "XA R5T T NewNo"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }

    trigger OnNewRecord(B: Boolean)
    var
        W: Codeunit "XA R5T Write";
        Own: Record "XA R5T Line" temporary;
    begin
        W.NewRow(Rec.Count());
        Own.Copy(Rec, true);
        Own.Init();
        Own.Id := 700 + Own.Count();
        Own.Insert();
        Rec.Id := 900;
    end;

    procedure Fill(E: Boolean)
    var
        P: Codeunit "XA R5T Prep";
    begin
        P.Fill(Rec);
        if E then
            Rec.DeleteAll();
    end;
}

page 89967 "XA R5T S Sub"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
}

page 89968 "XA R5T S SubIns"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
}

page 89969 "XA R5T S Open"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        Log: Codeunit "XA R5T Log";
    begin
        Log.Add('open');
    end;
}

page 89970 "XA R5T S ExtOpen"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
}

pageextension 89963 "XA R5T S ExtOpen X" extends "XA R5T S ExtOpen"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "XA R5T Log";
    begin
        Log.Add('xopen');
    end;
}

page 89971 "XA R5T S TabExt"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line2";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
}

page 89972 "XA R5T S FbIns"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    layout
    {
        area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } }
        area(FactBoxes) { part(Box; "XA R5T Box") { ApplicationArea = All; SubPageLink = Id = field(Id); } }
    }
}

page 89973 "XA R5T S Hidden"
{
    PageType = Worksheet;
    SourceTable = "XA R5T Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; Visible = false; } } } }
}

page 89974 "XA R5T Box"
{
    PageType = CardPart;
    SourceTable = "XA R5T Line";
    layout { area(Content) { field(BoxId; Rec.Id) { ApplicationArea = All; } } }

    var
        Log: Codeunit "XA R5T Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('box' + Format(Rec.Id));
    end;
}

codeunit 89966 "XA R5T Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"XA R5T S Sub", 'OnNewRecordEvent', '', false, false)]
    local procedure OnNewNoInsert(var Rec: Record "XA R5T Line"; BelowxRec: Boolean; var xRec: Record "XA R5T Line")
    var
        W: Codeunit "XA R5T Write";
    begin
        W.NewRow(-1);
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R5T S SubIns", 'OnNewRecordEvent', '', false, false)]
    local procedure OnNewInsert(var Rec: Record "XA R5T Line"; BelowxRec: Boolean; var xRec: Record "XA R5T Line")
    var
        W: Codeunit "XA R5T Write";
    begin
        W.NewRow(-1);
    end;
}
