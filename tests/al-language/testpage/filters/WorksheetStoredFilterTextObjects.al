// Fixtures of codeunit "XA R4F Tests" (WorksheetStoredFilterTextTests.al).

enum 89887 "XA R4F Plain"
{
    Extensible = false;
    value(0; A) { }
    value(1; B) { }
    value(2; C) { }
}

enum 89888 "XA R4F Cap"
{
    Extensible = false;
    value(0; A) { Caption = 'First one'; }
    value(1; B) { Caption = 'Second one'; }
    value(2; C) { Caption = 'Third one'; }
}

enum 89889 "XA R4F Ext"
{
    Extensible = true;
    value(0; A) { }
    value(1; B) { }
}

enumextension 89887 "XA R4F Ext More" extends "XA R4F Ext"
{
    value(50100; XC) { Caption = 'Added'; }
}

enum 89890 "XA R4F Emp"
{
    Extensible = false;
    value(0; A) { }
    value(1; B) { Caption = ''; }
    value(2; C) { }
}

enum 89891 "XA R4F Ml"
{
    Extensible = false;
    value(0; A) { CaptionML = ENU = 'Ay', DEU = 'Ah'; }
    value(1; B) { CaptionML = ENU = 'Bee', DEU = 'Beh'; }
    value(2; C) { CaptionML = ENU = 'Cee', DEU = 'Ceh'; }
}

table 89887 "XA R4F Line"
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
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Log: Codeunit "XA R4F Log";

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

codeunit 89887 "XA R4F Log"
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

codeunit 89888 "XA R4F Prep"
{
    // Row 1 and 4: Flag true, every enum at its second value, 2 January.
    procedure Fill(var Line: Record "XA R4F Line")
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

    procedure Apply(var Line: Record "XA R4F Line"; Kind: Text)
    begin
        case Kind of
            'f1':
                Line.SetRange(Flag, true);
            'fr':
                Line.SetRange(Flag, false, true);
            'fl':
                Line.SetFilter(Flag, '%1|%2', true, false);
            'fn':
                Line.SetFilter(Flag, '<>%1', true);
            'p1':
                Line.SetRange(Plain, Line.Plain::B);
            'd1':
                Line.SetRange(D, 20250102D);
            'all':
                begin
                    Line.SetRange(Flag, true);
                    Line.SetRange(Plain, Line.Plain::B);
                    Line.SetRange(Cap, Line.Cap::B);
                    Line.SetRange(Ext, Line.Ext::XC);
                    Line.SetRange(Emp, Line.Emp::B);
                    Line.SetRange(Ml, Line.Ml::B);
                end;
            'allne':
                begin
                    Line.SetFilter(Flag, '<>%1', false);
                    Line.SetFilter(Plain, '<>%1', Line.Plain::C);
                    Line.SetFilter(Cap, '<>%1', Line.Cap::C);
                    Line.SetFilter(Ext, '<>%1', Line.Ext::B);
                    Line.SetFilter(Emp, '<>%1', Line.Emp::C);
                    Line.SetFilter(Ml, '<>%1', Line.Ml::C);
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
            'allname':
                begin
                    Line.SetFilter(Flag, 'Yes');
                    Line.SetFilter(Plain, 'B');
                    Line.SetFilter(Cap, 'Second one');
                    Line.SetFilter(Ext, 'Added');
                    Line.SetFilter(Emp, '1');
                    Line.SetFilter(Ml, 'Bee');
                end;
        end;
    end;

    procedure Report(var Line: Record "XA R4F Line")
    var
        Log: Codeunit "XA R4F Log";
    begin
        Log.Add('R=' + Line.GetFilter(Flag) + '|' + Line.GetFilter(Plain) + '|' + Line.GetFilter(Cap) + '|' + Line.GetFilter(Ext) + '|' + Line.GetFilter(Emp) + '|' + Line.GetFilter(Ml) + '|' + Line.GetFilter(D) + ' Fs=' + Line.GetFilters());
    end;
}

page 89887 "XA R4F Temp"
{
    PageType = Worksheet;
    SourceTable = "XA R4F Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
    actions
    {
        area(Processing)
        {
            action(Noop) { ApplicationArea = All; trigger OnAction() begin end; }
            action(Rep) { ApplicationArea = All; trigger OnAction() begin P.Report(Rec); end; }
        }
    }

    var
        P: Codeunit "XA R4F Prep";

    procedure Fill()
    begin
        P.Fill(Rec);
    end;

    procedure Prep(Kind: Text)
    begin
        P.Apply(Rec, Kind);
    end;
}

page 89888 "XA R4F Stored"
{
    PageType = Worksheet;
    SourceTable = "XA R4F Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }
    actions
    {
        area(Processing)
        {
            action(Noop) { ApplicationArea = All; trigger OnAction() begin end; }
            action(Rep) { ApplicationArea = All; trigger OnAction() begin P.Report(Rec); end; }
        }
    }

    var
        P: Codeunit "XA R4F Prep";

    procedure Prep(Kind: Text)
    begin
        P.Apply(Rec, Kind);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaised()
    begin
    end;
}

page 89889 "XA R4F Ins"
{
    PageType = Worksheet;
    SourceTable = "XA R4F Line";
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }

    procedure Prep(Kind: Text)
    var
        P: Codeunit "XA R4F Prep";
    begin
        P.Apply(Rec, Kind);
    end;
}

page 89890 "XA R4F New"
{
    PageType = Worksheet;
    SourceTable = "XA R4F Line";
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }

    var
        Log: Codeunit "XA R4F Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    procedure Prep(Kind: Text)
    var
        P: Codeunit "XA R4F Prep";
    begin
        P.Apply(Rec, Kind);
    end;
}

page 89891 "XA R4F NewNo"
{
    PageType = Worksheet;
    SourceTable = "XA R4F Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(L) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(FlagCtl; Rec.Flag) { ApplicationArea = All; } } } }

    var
        Log: Codeunit "XA R4F Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    procedure Prep(Kind: Text)
    var
        P: Codeunit "XA R4F Prep";
    begin
        P.Apply(Rec, Kind);
    end;
}

codeunit 89889 "XA R4F Sub"
{
    var
        Log: Codeunit "XA R4F Log";

    [EventSubscriber(ObjectType::Page, Page::"XA R4F Stored", 'OnRaised', '', false, false)]
    local procedure OnStored()
    begin
        Log.Add('sub');
    end;
}
