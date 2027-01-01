// Fixtures of codeunit "XA R5L Tests" (WorksheetActionEnumTests.al). The enums are those of
// WorksheetStoredFilterTextObjects.al.

codeunit 89941 "XA R5L Log"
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

table 89941 "XA R5L Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
        field(3; Plain; Enum "XA R4F Plain") { }
        field(4; Cap; Enum "XA R4F Cap") { }
        field(5; Ext; Enum "XA R4F Ext") { }
        field(6; Emp; Enum "XA R4F Emp") { }
        field(7; Ml; Enum "XA R4F Ml") { }
        field(8; D; Date) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    var
        Log: Codeunit "XA R5L Log";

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

codeunit 89942 "XA R5L Prep"
{
    // Row 1 and 4: Flag true, every enum at its second value, 2 January.
    procedure Fill(var Line: Record "XA R5L Line")
    var
        I: Integer;
    begin
        Line.DeleteAll();
        for I := 1 to 6 do begin
            Line.Init();
            Line.Id := I;
            Line.Flag := I mod 3 = 1;
            Line.Plain := Enum::"XA R4F Plain".FromInteger(I mod 3);
            Line.Cap := Enum::"XA R4F Cap".FromInteger(I mod 3);
            Line.Ext := ExtOf(I mod 3);
            Line.Emp := Enum::"XA R4F Emp".FromInteger(I mod 3);
            Line.Ml := Enum::"XA R4F Ml".FromInteger(I mod 3);
            Line.D := DMY2Date(1 + I mod 3, 1, 2025);
            Line.Insert();
        end;
    end;

    local procedure ExtOf(K: Integer): Enum "XA R4F Ext"
    begin
        case K of
            0:
                exit("XA R4F Ext"::A);
            1:
                exit("XA R4F Ext"::XC);
            else
                exit("XA R4F Ext"::B);
        end;
    end;

    procedure Apply(var Line: Record "XA R5L Line"; Kind: Text)
    begin
        case Kind of
            'f1':
                Line.SetRange(Flag, true);
            'all':
                begin
                    Line.SetRange(Flag, true);
                    Line.SetRange(Plain, Line.Plain::B);
                    Line.SetRange(Cap, Line.Cap::B);
                    Line.SetRange(Ext, Line.Ext::XC);
                    Line.SetRange(Emp, Line.Emp::B);
                    Line.SetRange(Ml, Line.Ml::B);
                end;
            'alllist':
                begin
                    Line.SetFilter(Flag, '%1|%2', true, false);
                    Line.SetFilter(Plain, '%1|%2', Line.Plain::A, Line.Plain::B);
                    Line.SetFilter(Cap, '%1|%2', Line.Cap::A, Line.Cap::B);
                    Line.SetFilter(Ext, '%1|%2', Line.Ext::A, Line.Ext::XC);
                    Line.SetFilter(Emp, '%1|%2', Line.Emp::A, Line.Emp::B);
                    Line.SetFilter(Ml, '%1|%2', Line.Ml::A, Line.Ml::B);
                end;
            'allrange':
                begin
                    Line.SetRange(Flag, true);
                    Line.SetRange(Plain, Line.Plain::A, Line.Plain::B);
                    Line.SetRange(Cap, Line.Cap::A, Line.Cap::B);
                    Line.SetRange(Ext, Line.Ext::B, Line.Ext::XC);
                    Line.SetRange(Emp, Line.Emp::A, Line.Emp::B);
                    Line.SetRange(Ml, Line.Ml::A, Line.Ml::B);
                end;
            'allbc':
                begin
                    Line.SetFilter(Plain, '%1|%2', Line.Plain::B, Line.Plain::C);
                    Line.SetFilter(Cap, '%1|%2', Line.Cap::B, Line.Cap::C);
                    Line.SetFilter(Ext, '%1|%2', Line.Ext::XC, Line.Ext::B);
                    Line.SetFilter(Emp, '%1|%2', Line.Emp::B, Line.Emp::C);
                    Line.SetFilter(Ml, '%1|%2', Line.Ml::B, Line.Ml::C);
                end;
            'rngbc':
                begin
                    Line.SetRange(Plain, Line.Plain::B, Line.Plain::C);
                    Line.SetRange(Cap, Line.Cap::B, Line.Cap::C);
                    Line.SetRange(Emp, Line.Emp::B, Line.Emp::C);
                    Line.SetRange(Ml, Line.Ml::B, Line.Ml::C);
                end;
        end;
    end;

    procedure Report(var Line: Record "XA R5L Line")
    var
        Log: Codeunit "XA R5L Log";
    begin
        Log.Add('R=' + Line.GetFilter(Flag) + '|' + Line.GetFilter(Plain) + '|' + Line.GetFilter(Cap) + '|' + Line.GetFilter(Ext) + '|' + Line.GetFilter(Emp) + '|' + Line.GetFilter(Ml) + '|' + Line.GetFilter(D) + ' Fs=' + Line.GetFilters());
    end;
}

page 89941 "XA R5L Temp"
{
    PageType = Worksheet;
    SourceTable = "XA R5L Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
    actions
    {
        area(Processing)
        {
            action(Noop) { ApplicationArea = All; trigger OnAction() begin end; }
            action(Flt) { ApplicationArea = All; trigger OnAction() begin Rec.SetRange(Id, 2, 4); CurrPage.Update(false); end; }
            action(Mov) { ApplicationArea = All; trigger OnAction() begin Rec.FindLast(); CurrPage.Update(false); end; }
            action(Rep) { ApplicationArea = All; trigger OnAction() begin P.Report(Rec); end; }
        }
    }

    var
        P: Codeunit "XA R5L Prep";

    procedure Fill()
    begin
        P.Fill(Rec);
    end;

    procedure Prep(Kind: Text)
    begin
        P.Apply(Rec, Kind);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

page 89942 "XA R5L Stored"
{
    PageType = Worksheet;
    SourceTable = "XA R5L Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
    actions
    {
        area(Processing)
        {
            action(Noop) { ApplicationArea = All; trigger OnAction() begin end; }
            action(Flt) { ApplicationArea = All; trigger OnAction() begin Rec.SetRange(Id, 2, 4); CurrPage.Update(false); end; }
            action(Mov) { ApplicationArea = All; trigger OnAction() begin Rec.FindLast(); CurrPage.Update(false); end; }
            action(Rep) { ApplicationArea = All; trigger OnAction() begin P.Report(Rec); end; }
        }
    }

    var
        P: Codeunit "XA R5L Prep";

    procedure Prep(Kind: Text)
    begin
        P.Apply(Rec, Kind);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

page 89943 "XA R5L Extended"
{
    PageType = Worksheet;
    SourceTable = "XA R5L Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(Rep) { ApplicationArea = All; trigger OnAction() begin P.Report(Rec); end; } } }

    var
        P: Codeunit "XA R5L Prep";

    procedure Prep(Kind: Text)
    begin
        P.Apply(Rec, Kind);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

pageextension 89941 "XA R5L Extended More" extends "XA R5L Extended"
{
    layout { addlast(L) { field(CapCtl; Rec.Cap) { ApplicationArea = All; } } }

    trigger OnAfterGetRecord()
    begin
        Log.Add('x' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "XA R5L Log";
}

page 89944 "XA R5L Box"
{
    PageType = CardPart;
    SourceTable = "XA R5L Line";
    layout { area(Content) { field(BoxId; Rec.Id) { ApplicationArea = All; } } }

    var
        Log: Codeunit "XA R5L Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('box' + Format(Rec.Id));
    end;
}

page 89945 "XA R5L FactBox"
{
    PageType = Worksheet;
    SourceTable = "XA R5L Line";
    InsertAllowed = false;
    layout
    {
        area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } }
        area(FactBoxes) { part(Box; "XA R5L Box") { ApplicationArea = All; SubPageLink = Id = field(Id); } }
    }
    actions { area(Processing) { action(Rep) { ApplicationArea = All; trigger OnAction() begin P.Report(Rec); end; } } }

    var
        P: Codeunit "XA R5L Prep";

    procedure Prep(Kind: Text)
    begin
        P.Apply(Rec, Kind);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

page 89946 "XA R5L Temp View"
{
    PageType = Worksheet;
    SourceTable = "XA R5L Line";
    SourceTableTemporary = true;
    SourceTableView = where(Flag = const(true), Plain = const(B), Cap = const(B), Ext = const(XC), Emp = const(B), Ml = const(B));
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(Rep) { ApplicationArea = All; trigger OnAction() begin P.Report(Rec); end; } } }

    var
        P: Codeunit "XA R5L Prep";

    procedure Fill()
    begin
        P.Fill(Rec);
    end;
}

page 89947 "XA R5L Stored View"
{
    PageType = Worksheet;
    SourceTable = "XA R5L Line";
    SourceTableView = where(Flag = const(true), Plain = const(B), Cap = const(B), Ext = const(XC), Emp = const(B), Ml = const(B));
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(Rep) { ApplicationArea = All; trigger OnAction() begin P.Report(Rec); end; } } }

    var
        P: Codeunit "XA R5L Prep";
}

codeunit 89944 "XA R5L Sub"
{
    var
        Log: Codeunit "XA R5L Log";

    [EventSubscriber(ObjectType::Page, Page::"XA R5L Temp", 'OnRaised', '', false, false)]
    local procedure OnTemp()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R5L Stored", 'OnRaised', '', false, false)]
    local procedure OnStored()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R5L Extended", 'OnRaised', '', false, false)]
    local procedure OnExtended()
    begin
        Log.Add('sub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA R5L FactBox", 'OnRaised', '', false, false)]
    local procedure OnFactBox()
    begin
        Log.Add('sub');
    end;
}
