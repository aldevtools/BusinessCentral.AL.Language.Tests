// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: none (own tables 69913 - 69915, pages 69713 - 69730, codeunits 69307 and 69308)
//   (writer TVM)
// local object: the pages' own source, part, mode and control properties are under test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 10754: what SetValue on a TestPage opened with OpenView does, by source (temporary or stored), field
//   (primary key, other field, variable), part, page type, trigger, value and route.
// Result (27.5, 28.5 and 29.0 alike):
//   - SetValue of another value on the single primary key field of an existing row does not change it, on OpenView, OpenEdit and view
//     run mode, over a temporary or stored table, a Card or a List, and in a part: no error, the control keeps the old value. No rename
//     runs. A table or page OnValidate on the key still runs. A text longer than the field also raises nothing without such a
//     trigger, on OpenView and OpenEdit, also in a part; with one it raises and no trigger runs.
//   - A field of a composite primary key shows the typed value (also overlong on a stored Card; an Integer given 'abc' raises), but no rename runs and Close leaves
//     the row.
//   - A new row (OpenNew, New()): the control takes the typed key; an overlong key raises at Close.
//   - A field outside the key is written, on OpenView too; overlong Text or Code raises at Close, not at SetValue. An Integer given
//     'abc' raises at SetValue.
// Not repeated here: TestPageReadOnlySetValue.al (codeunit RSV Tests) pins that a field outside the key of a stored Card is written
//   on OpenView and on RunPageMode = View.
// Also ignored, with no page or table modify or rename trigger running (the TVM Trg cells): after CurrPage.Editable in OnInit or
//   OnOpenPage(true), on a row reached by GoToKey, GoToRecord, Next, Last or a filter, and in a part whose host shows no row.
// Not measured: a composite key on a temporary table, a key field of a stored part row, a page extension or event subscriber on the
//   field, RunModal and Trap other than through RunPageMode = View.
// The first cells assert one string: page and control Editable(), whether the SetValue failed, its error text, the value the control reads
//   after it, the OnValidate log (t = table field, p = page control) and either how Close ended (temporary) or the rows before and after
//   Close (stored).
// Key cells (the end of the codeunit): composite, Integer and secondary keys, table and page triggers on the key (log: n = table
//   OnRename), a new row, a part row, and overlong text in a field outside the key.

table 69913 "TVM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Code2; Code[10]) { }
        field(4; Trig; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "TVM Log";
            begin
                Log.Add('t');
            end;
        }
        field(5; Ro; Code[10]) { }
        field(6; Num; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 69307 "TVM Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry;
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure FillThree(var Row: Record "TVM Row")
    var
        No: Integer;
    begin
        for No := 1 to 3 do begin
            Row.Init();
            Row."No." := 'R' + Format(No);
            Row.Insert();
        end;
        Row.FindFirst();
    end;

    procedure Fill(var Row: Record "TVM Row")
    begin
        Row.Init();
        Row."No." := 'H';
        Row.Name := 'name';
        Row.Code2 := 'c';
        Row.Trig := 't';
        Row.Ro := 'r';
        Row.Num := 1;
        Row.Insert();
    end;
}

page 69722 "TVM Part"
{
    PageType = ListPart;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.FillThree(Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    procedure UpdateNoSave()
    begin
        CurrPage.Update(false);
    end;
}

page 69713 "TVM Temp Host Part Asked"
{
    PageType = Card;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(PartUpdate; AskPartUpdate()) { ApplicationArea = All; Caption = 'Part Update'; }
            part(Lines; "TVM Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Fill(Rec);
    end;

    local procedure AskPartUpdate(): Text
    begin
        CurrPage.Lines.Page.UpdateNoSave();
        exit('U');
    end;
}

page 69714 "TVM Temp Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(CodeCtl; Rec.Code2) { ApplicationArea = All; }
            field(TrigCtl; Rec.Trig)
                {
                    ApplicationArea = All;

                trigger OnValidate()
                var
                    Log: Codeunit "TVM Log";
                begin
                    Log.Add('p');
                end;
                }
            field(RoCtl; Rec.Ro) { ApplicationArea = All; Editable = false; }
            field(NumCtl; Rec.Num) { ApplicationArea = All; }
            field(NoteCtl; Note) { ApplicationArea = All; Caption = 'Note'; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Fill(Rec);
    end;

    var
        Note: Code[10];
}

page 69715 "TVM Temp Card With Part"
{
    PageType = Card;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(CodeCtl; Rec.Code2) { ApplicationArea = All; }
            field(TrigCtl; Rec.Trig)
                {
                    ApplicationArea = All;

                trigger OnValidate()
                var
                    Log: Codeunit "TVM Log";
                begin
                    Log.Add('p');
                end;
                }
            field(RoCtl; Rec.Ro) { ApplicationArea = All; Editable = false; }
            field(NumCtl; Rec.Num) { ApplicationArea = All; }
            field(NoteCtl; Note) { ApplicationArea = All; Caption = 'Note'; }
            part(Lines; "TVM Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Fill(Rec);
    end;

    var
        Note: Code[10];
}

page 69716 "TVM Stored Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(CodeCtl; Rec.Code2) { ApplicationArea = All; }
            field(TrigCtl; Rec.Trig)
                {
                    ApplicationArea = All;

                trigger OnValidate()
                var
                    Log: Codeunit "TVM Log";
                begin
                    Log.Add('p');
                end;
                }
            field(RoCtl; Rec.Ro) { ApplicationArea = All; Editable = false; }
            field(NumCtl; Rec.Num) { ApplicationArea = All; }
            field(NoteCtl; Note) { ApplicationArea = All; Caption = 'Note'; }
        }
    }

    var
        Note: Code[10];
}

page 69717 "TVM Stored Card With Part"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(CodeCtl; Rec.Code2) { ApplicationArea = All; }
            field(TrigCtl; Rec.Trig)
                {
                    ApplicationArea = All;

                trigger OnValidate()
                var
                    Log: Codeunit "TVM Log";
                begin
                    Log.Add('p');
                end;
                }
            field(RoCtl; Rec.Ro) { ApplicationArea = All; Editable = false; }
            field(NumCtl; Rec.Num) { ApplicationArea = All; }
            field(NoteCtl; Note) { ApplicationArea = All; Caption = 'Note'; }
            part(Lines; "TVM Part") { ApplicationArea = All; }
        }
    }

    var
        Note: Code[10];
}

page 69718 "TVM Temp List"
{
    PageType = List;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(NoteCtl; Note) { ApplicationArea = All; Caption = 'Note'; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Fill(Rec);
    end;

    var
        Note: Code[10];
}

page 69719 "TVM Stored List"
{
    PageType = List;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(NoteCtl; Note) { ApplicationArea = All; Caption = 'Note'; }
            }
        }
    }

    var
        Note: Code[10];
}

page 69720 "TVM Temp Card Key Trigger"
{
    PageType = Card;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.")
                {
                    ApplicationArea = All;

                trigger OnValidate()
                var
                    Log: Codeunit "TVM Log";
                begin
                    Log.Add('p');
                end;
                }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Fill(Rec);
    end;
}

page 69721 "TVM Temp Card Not Editable"
{
    PageType = Card;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Fill(Rec);
    end;
}

page 69724 "TVM Temp Host Part Constant"
{
    PageType = Card;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(PartUpdate; ConstantText()) { ApplicationArea = All; Caption = 'Part Update'; }
            part(Lines; "TVM Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Fill(Rec);
    end;

    local procedure ConstantText(): Text
    begin
        exit('U');
    end;
}

page 69725 "TVM Stored Host Part Asked"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(PartUpdate; AskPartUpdate()) { ApplicationArea = All; Caption = 'Part Update'; }
            part(Lines; "TVM Part") { ApplicationArea = All; }
        }
    }

    local procedure AskPartUpdate(): Text
    begin
        CurrPage.Lines.Page.UpdateNoSave();
        exit('U');
    end;
}

page 69726 "TVM Stored Card Fill On Open"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(CodeCtl; Rec.Code2) { ApplicationArea = All; }
            field(TrigCtl; Rec.Trig)
                {
                    ApplicationArea = All;

                trigger OnValidate()
                var
                    Log: Codeunit "TVM Log";
                begin
                    Log.Add('p');
                end;
                }
            field(RoCtl; Rec.Ro) { ApplicationArea = All; Editable = false; }
            field(NumCtl; Rec.Num) { ApplicationArea = All; }
            field(NoteCtl; Note) { ApplicationArea = All; Caption = 'Note'; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Fill(Rec);
    end;

    var
        Note: Code[10];
}

page 69723 "TVM Launcher"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    actions
    {
        area(Processing)
        {
            action(ViewTemp)
            {
                ApplicationArea = All;
                RunObject = page "TVM Temp Card";
                RunPageMode = View;
            }
            action(ViewStored)
            {
                ApplicationArea = All;
                RunObject = page "TVM Stored Card";
                RunPageMode = View;
            }
        }
    }
}

table 69914 "TVM Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Code[10]) { }
        field(2; K2; Integer) { }
        field(3; Name; Text[30]) { }
    }
    keys
    {
        key(PK; K1, K2) { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnRename()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('n');
    end;
}

table 69915 "TVM Keyed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "TVM Log";
            begin
                Log.Add('t');
            end;
        }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnRename()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('n');
    end;
}

page 69727 "TVM Pair Card"
{
    PageType = Card;
    SourceTable = "TVM Pair";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(K1Ctl; Rec.K1) { ApplicationArea = All; }
            field(K2Ctl; Rec.K2) { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 69728 "TVM Keyed Card"
{
    PageType = Card;
    SourceTable = "TVM Keyed";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }
}

page 69729 "TVM Keyed Card Trigger"
{
    PageType = Card;
    SourceTable = "TVM Keyed";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id)
            {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "TVM Log";
                    begin
                        Log.Add('p');
                    end;
                }
        }
    }
}

page 69730 "TVM Stored Card Key Trigger"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.")
            {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "TVM Log";
                    begin
                        Log.Add('p');
                    end;
                }
        }
    }
}

table 69916 "TVM Trg Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('M');
    end;

    trigger OnRename()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('R');
    end;
}

page 69731 "TVM Trg Card"
{
    PageType = Card;
    SourceTable = "TVM Trg Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('o');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('g');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('c');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('m');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('q');
        exit(true);
    end;
}

page 69732 "TVM Trg List"
{
    PageType = List;
    SourceTable = "TVM Trg Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('o');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('g');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('c');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('m');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('q');
        exit(true);
    end;
}

page 69733 "TVM Trg Extended Card"
{
    PageType = Card;
    SourceTable = "TVM Trg Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

pageextension 69733 "TVM Trg Card Ext" extends "TVM Trg Extended Card"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('x');
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('y');
        exit(true);
    end;
}

page 69734 "TVM Init Closed Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        CurrPage.Editable(false);
    end;
}

page 69735 "TVM Init Open Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        CurrPage.Editable(true);
    end;
}

page 69736 "TVM Open Open Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(true);
    end;
}

page 69737 "TVM Host May Be Empty"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "TVM Part") { ApplicationArea = All; }
        }
    }
}

codeunit 69308 "TVM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TVM Log";

    local procedure Initialize()
    var
        Row: Record "TVM Row";
        Pair: Record "TVM Pair";
        Keyed: Record "TVM Keyed";
    begin
        Row.DeleteAll();
        Pair.DeleteAll();
        Keyed.DeleteAll();
        Log.Clear();
    end;

    local procedure Rows(): Text
    var
        Row: Record "TVM Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '/' + Row.Name + '/' + Row.Code2 + '/' + Row.Trig + '/' + Row.Ro + '/' + Format(Row.Num) + ',';
            until Row.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure TestField_SetValue_TempCardAskedPart_OpenViewReopen_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Host Part Asked";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetAHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseA(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardAskedPart_OpenViewReopen_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Host Part Asked";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetAHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseA(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardAskedPart_OpenViewReopen_Key_Same_KeepsValue()
    // CLAIM: SetValue of the value it holds on the primary key field of a temporary Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing (the asserted string cannot tell a write of the same value from none).
    var
        P: TestPage "TVM Temp Host Part Asked";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetAHostNo(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseA(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardAskedPart_OpenViewReopen_Key_Empty_KeepsValue()
    // CLAIM: SetValue of an empty text on the primary key field of a temporary Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Host Part Asked";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetAHostNo(P, ''));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseA(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardAskedPart_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card with a part and a control that asks its Update(false), after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Host Part Asked";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetAHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseA(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardAskedPart_OpenViewReopen_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Host Part Asked";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetANameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseA(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardAskedPart_OpenViewReopen_Name_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on a Text field outside the key of a temporary Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing and Close raises.
    var
        P: TestPage "TVM Temp Host Part Asked";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetANameCtl(P, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ01234'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseA(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=ABCDEFGHIJKLMNOPQRSTUVWXYZ01234;log=;close=No/The length of the string is 31, but it must be less than or equal to 30 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ01234' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardAskedPart_OpenEditReopen_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card with a part and a control that asks its Update(false), after a second OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Host Part Asked";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Close();
        Log.Clear();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetAHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseA(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes/Yes;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Code_Other_TakesValue()
    // CLAIM: SetValue of another value on a Code field outside the key of a temporary Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.CodeCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBCodeCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.CodeCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=K;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_TrigField_Other_TakesValue()
    // CLAIM: SetValue of another value on a field with OnValidate outside the key of a temporary Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.TrigCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBTrigCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.TrigCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=K;log=tp;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_NotEditableField_Other_TakesValue()
    // CLAIM: SetValue of another value on an Editable = false control outside the key of a temporary Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.RoCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBRoCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.RoCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=K;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Integer_Other_TakesValue()
    // CLAIM: SetValue of another value on an Integer field outside the key of a temporary Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NumCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBNumCtl(P, '7'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NumCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=7;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Variable_Other_TakesValue()
    // CLAIM: SetValue of another value on a page variable control of a temporary Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NoteCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBNoteCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NoteCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/Yes;ok=Yes;err=;value=K;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary Card, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenViewReopen_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card, after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenEdit_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes/Yes;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_RunViewMode_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card, after RunPageMode = View, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card";
        Launcher: TestPage "TVM Launcher";
        Seen: Text;
    begin
        Initialize();
        Launcher.OpenEdit();
        P.Trap();
        Launcher.ViewTemp.Invoke();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Name_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on a Text field outside the key of a temporary Card, after OpenView, raises nothing and Close raises.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBNameCtl(P, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ01234'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=ABCDEFGHIJKLMNOPQRSTUVWXYZ01234;log=;close=No/The length of the string is 31, but it must be less than or equal to 30 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ01234' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenViewReopen_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card, after a second OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenEdit_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card, after OpenEdit, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes/Yes;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_RunViewMode_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card, after RunPageMode = View, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Launcher: TestPage "TVM Launcher";
        Seen: Text;
    begin
        Initialize();
        Launcher.OpenEdit();
        P.Trap();
        Launcher.ViewTemp.Invoke();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Integer_NotAnInteger_Raises()
    // CLAIM: SetValue of 'abc' on an Integer field outside the key of a temporary Card, after OpenView, raises.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NumCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBNumCtl(P, 'abc'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NumCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=No;err=Validation error for Field: NumCtl,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Num''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)'';value=1;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Key_Empty_KeepsValue()
    // CLAIM: SetValue of an empty text on the primary key field of a temporary Card, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBHostNo(P, ''));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Key_Same_KeepsValue()
    // CLAIM: SetValue of the value it holds on the primary key field of a temporary Card, after OpenView, raises nothing (the asserted string cannot tell a write of the same value from none).
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetBHostNo(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseB(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Code_Other_TakesValue()
    // CLAIM: SetValue of another value on a Code field outside the key of a stored Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.CodeCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDCodeCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.CodeCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=K;log=;rows=H/name/C/T/R/1,;closed=H/name/K/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_NotEditableField_Other_TakesValue()
    // CLAIM: SetValue of another value on an Editable = false control outside the key of a stored Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.RoCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDRoCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.RoCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=K;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/K/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Integer_Other_TakesValue()
    // CLAIM: SetValue of another value on an Integer field outside the key of a stored Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NumCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDNumCtl(P, '7'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NumCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=7;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/7,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Variable_Other_TakesValue()
    // CLAIM: SetValue of another value on a page variable control of a stored Card, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NoteCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDNoteCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NoteCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/Yes;ok=Yes;err=;value=K;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenViewReopen_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card, after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes/Yes;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_RunViewMode_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card, after RunPageMode = View, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card";
        Launcher: TestPage "TVM Launcher";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        Launcher.OpenEdit();
        P.Trap();
        Launcher.ViewStored.Invoke();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Name_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on a Text field outside the key of a stored Card, after OpenView, raises nothing and Close raises.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDNameCtl(P, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ01234'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseD(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=ABCDEFGHIJKLMNOPQRSTUVWXYZ01234;log=;rows=H/name/C/T/R/1,;close=No/The length of the string is 31, but it must be less than or equal to 30 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ01234;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenViewReopen_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a stored Card, after a second OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;rows=H/name/C/T/R/1,;closed=H/Other/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a stored Card, after OpenEdit, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes/Yes;ok=Yes;err=;value=Other;log=;rows=H/name/C/T/R/1,;closed=H/Other/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Integer_NotAnInteger_Raises()
    // CLAIM: SetValue of 'abc' on an Integer field outside the key of a stored Card, after OpenView, raises.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NumCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDNumCtl(P, 'abc'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NumCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=No;err=Validation error for Field: NumCtl,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Num''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)'';value=1;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Key_Empty_KeepsValue()
    // CLAIM: SetValue of an empty text on the primary key field of a stored Card, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDHostNo(P, ''));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_Key_Same_KeepsValue()
    // CLAIM: SetValue of the value it holds on the primary key field of a stored Card, after OpenView, raises nothing (the asserted string cannot tell a write of the same value from none).
    var
        P: TestPage "TVM Stored Card";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDHostNo(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardConstantPart_OpenViewReopen_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card with a part and a constant control, after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Host Part Constant";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetJHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseJ(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardConstantPart_OpenViewReopen_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card with a part and a constant control, after a second OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Host Part Constant";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetJNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseJ(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardConstantPart_OpenViewReopen_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary Card with a part and a constant control, after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Host Part Constant";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetJHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseJ(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardConstantPart_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card with a part and a constant control, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Host Part Constant";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetJHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseJ(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardAskedPart_OpenViewReopen_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Host Part Asked";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardAskedPart_OpenViewReopen_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a stored Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Host Part Asked";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;rows=H/name/C/T/R/1,;closed=H/Other/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardAskedPart_OpenViewReopen_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card with a part and a control that asks its Update(false), after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Host Part Asked";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        P.Close();
        Log.Clear();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardAskedPart_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card with a part and a control that asks its Update(false), after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Host Part Asked";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardFilledOnOpen_OpenViewReopen_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card whose OnOpenPage inserts the row, after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card Fill On Open";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        Row.DeleteAll();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetLHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardFilledOnOpen_OpenViewReopen_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a stored Card whose OnOpenPage inserts the row, after a second OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card Fill On Open";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        Row.DeleteAll();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetLNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;rows=H/name/C/T/R/1,;closed=H/Other/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardFilledOnOpen_OpenViewReopen_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card whose OnOpenPage inserts the row, after a second OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card Fill On Open";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        P.Close();
        Log.Clear();
        Row.DeleteAll();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetLHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardFilledOnOpen_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card whose OnOpenPage inserts the row, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card Fill On Open";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetLHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card with a part, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetCHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseC(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenView_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card with a part, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetCNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseC(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenView_Variable_Other_TakesValue()
    // CLAIM: SetValue of another value on a page variable control of a temporary Card with a part, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NoteCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetCNoteCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NoteCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseC(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/Yes;ok=Yes;err=;value=K;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenView_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary Card with a part, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetCHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseC(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardPart_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card with a part, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card With Part";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetEHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardPart_OpenView_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a stored Card with a part, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card With Part";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetENameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;rows=H/name/C/T/R/1,;closed=H/Other/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardPart_OpenView_Variable_Other_TakesValue()
    // CLAIM: SetValue of another value on a page variable control of a stored Card with a part, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored Card With Part";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NoteCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetENoteCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NoteCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/Yes;ok=Yes;err=;value=K;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardPart_OpenView_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card with a part, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card With Part";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetEHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempList_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary List, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp List";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetFHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseF(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempList_OpenView_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary List, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp List";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetFNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseF(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempList_OpenView_Variable_Other_TakesValue()
    // CLAIM: SetValue of another value on a page variable control of a temporary List, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp List";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NoteCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetFNoteCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NoteCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseF(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/Yes;ok=Yes;err=;value=K;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempList_OpenView_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary List, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp List";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetFHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseF(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempList_OpenEdit_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary List, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp List";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetFHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseF(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes/Yes;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored List, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored List";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetGHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenView_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a stored List, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored List";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetGNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;rows=H/name/C/T/R/1,;closed=H/Other/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenView_Variable_Other_TakesValue()
    // CLAIM: SetValue of another value on a page variable control of a stored List, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Stored List";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NoteCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetGNoteCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NoteCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/Yes;ok=Yes;err=;value=K;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenView_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored List, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored List";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetGHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenEdit_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored List, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored List";
        Row: Record "TVM Row";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetGHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes/Yes;ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardKeyTrigger_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card whose key control has OnValidate, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetHHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseH(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=p;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardKeyTrigger_OpenView_Key_TooLong_Raises()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary Card whose key control has OnValidate, after OpenView, raises and the control keeps its value.
    var
        P: TestPage "TVM Temp Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetHHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseH(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=No;err=Validation error for Field: HostNo,  Message = ''The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK (Select Refresh to discard errors)'';value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardKeyTrigger_OpenView_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card whose key control has OnValidate, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetHNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseH(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardNotEditable_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card with Editable = false, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card Not Editable";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetIHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseI(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardNotEditable_OpenView_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary Card with Editable = false, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card Not Editable";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetIHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseI(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardNotEditable_OpenView_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a temporary Card with Editable = false, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card Not Editable";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + '/' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetINameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseI(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No/No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [TryFunction]
    local procedure TrySetAHostNo(var P: TestPage "TVM Temp Host Part Asked"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetANameCtl(var P: TestPage "TVM Temp Host Part Asked"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetBCodeCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.CodeCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetBHostNo(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetBNameCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetBNoteCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.NoteCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetBNumCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.NumCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetBRoCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.RoCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetBTrigCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.TrigCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetCHostNo(var P: TestPage "TVM Temp Card With Part"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetCNameCtl(var P: TestPage "TVM Temp Card With Part"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetCNoteCtl(var P: TestPage "TVM Temp Card With Part"; Value: Text)
    begin
        P.NoteCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetDCodeCtl(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.CodeCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetDHostNo(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetDNameCtl(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetDNoteCtl(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.NoteCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetDNumCtl(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.NumCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetDRoCtl(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.RoCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetEHostNo(var P: TestPage "TVM Stored Card With Part"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetENameCtl(var P: TestPage "TVM Stored Card With Part"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetENoteCtl(var P: TestPage "TVM Stored Card With Part"; Value: Text)
    begin
        P.NoteCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetFHostNo(var P: TestPage "TVM Temp List"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetFNameCtl(var P: TestPage "TVM Temp List"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetFNoteCtl(var P: TestPage "TVM Temp List"; Value: Text)
    begin
        P.NoteCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetGHostNo(var P: TestPage "TVM Stored List"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetGNameCtl(var P: TestPage "TVM Stored List"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetGNoteCtl(var P: TestPage "TVM Stored List"; Value: Text)
    begin
        P.NoteCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetHHostNo(var P: TestPage "TVM Temp Card Key Trigger"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetHNameCtl(var P: TestPage "TVM Temp Card Key Trigger"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetIHostNo(var P: TestPage "TVM Temp Card Not Editable"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetINameCtl(var P: TestPage "TVM Temp Card Not Editable"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetJHostNo(var P: TestPage "TVM Temp Host Part Constant"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetJNameCtl(var P: TestPage "TVM Temp Host Part Constant"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetKHostNo(var P: TestPage "TVM Stored Host Part Asked"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetKNameCtl(var P: TestPage "TVM Stored Host Part Asked"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetLHostNo(var P: TestPage "TVM Stored Card Fill On Open"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetLNameCtl(var P: TestPage "TVM Stored Card Fill On Open"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TryCloseA(var P: TestPage "TVM Temp Host Part Asked")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseB(var P: TestPage "TVM Temp Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseC(var P: TestPage "TVM Temp Card With Part")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseD(var P: TestPage "TVM Stored Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseF(var P: TestPage "TVM Temp List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseH(var P: TestPage "TVM Temp Card Key Trigger")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseI(var P: TestPage "TVM Temp Card Not Editable")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseJ(var P: TestPage "TVM Temp Host Part Constant")
    begin
        P.Close();
    end;

    // The key cells: what makes a field the key field, triggers on it, new rows, part rows, overlong text outside the key.
    local procedure Fill()
    var
        Row: Record "TVM Row";
    begin
        Log.Fill(Row);
    end;

    local procedure SeedPair()
    var
        Pair: Record "TVM Pair";
    begin
        Pair.K1 := 'H';
        Pair.K2 := 1;
        Pair.Name := 'name';
        Pair.Insert();
    end;

    local procedure SeedKeyed()
    var
        Keyed: Record "TVM Keyed";
    begin
        Keyed.Id := 'H';
        Keyed.Name := 'name';
        Keyed.Insert();
    end;

    local procedure KeyRows(): Text
    var
        Row: Record "TVM Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '/' + Row.Name + ',';
            until Row.Next() = 0;
        exit(Result);
    end;

    local procedure Pairs(): Text
    var
        Pair: Record "TVM Pair";
        Result: Text;
    begin
        if Pair.FindSet() then
            repeat
                Result += Pair.K1 + '/' + Format(Pair.K2) + '/' + Pair.Name + ',';
            until Pair.Next() = 0;
        exit(Result);
    end;

    local procedure Keyeds(): Text
    var
        Keyed: Record "TVM Keyed";
        Result: Text;
    begin
        if Keyed.FindSet() then
            repeat
                Result += Keyed.Id + '/' + Keyed.Name + ',';
            until Keyed.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenEdit_FirstKey_Other_ShownNotSaved()
    // CLAIM: SetValue of another value on the first field of a composite key of a stored Card over a composite key, after OpenEdit, raises nothing, the control shows the value and no rename runs.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.K1Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK1Ctl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K1Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=K;log=;rows=H/1/name,;closed=H/1/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenEdit_FirstKey_TooLong_ShownNotSaved()
    // CLAIM: SetValue of a text longer than the field on the first field of a composite key of a stored Card over a composite key, after OpenEdit, raises nothing, the control shows the value and no rename runs.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.K1Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK1Ctl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K1Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=ABCDEFGHIJK;log=;rows=H/1/name,;closed=H/1/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenEdit_SecondKey_Other_ShownNotSaved()
    // CLAIM: SetValue of another value on the second field of a composite key of a stored Card over a composite key, after OpenEdit, raises nothing, the control shows the value and no rename runs.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.K2Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK2Ctl(P, '2'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K2Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=2;log=;rows=H/1/name,;closed=H/1/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenEdit_SecondKey_NotAnInteger_Raises()
    // CLAIM: SetValue of 'abc' on the second field of a composite key of a stored Card over a composite key, after OpenEdit, raises.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.K2Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK2Ctl(P, 'abc'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K2Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=No;err=Validation error for Field: K2Ctl,  Message = ''Your entry of ''abc'' is not an acceptable value for ''K2''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)'';value=1;log=;rows=H/1/name,;closed=H/1/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenEdit_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a stored Card over a composite key, after OpenEdit, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=Other;log=;rows=H/1/name,;closed=H/1/Other,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCard_OpenEdit_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card whose key field has a table OnValidate, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=H;log=t;rows=H/name,;closed=H/name,;endlog=t' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCard_OpenEdit_Key_TooLong_Raises()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card whose key field has a table OnValidate, after OpenEdit, raises and the control keeps its value.
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=No;err=Validation error for Field: IdCtl,  Message = ''The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK (Select Refresh to discard errors)'';value=H;log=;rows=H/name,;closed=H/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCard_OpenEdit_Key_Same_KeepsValue()
    // CLAIM: SetValue of the value it holds on the primary key field of a stored Card whose key field has a table OnValidate, after OpenEdit, raises nothing and keeps the value; the log shows which OnValidate ran.
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=H;log=t;rows=H/name,;closed=H/name,;endlog=t' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCardTrigger_OpenEdit_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card whose key has a table and a control OnValidate, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=H;log=tp;rows=H/name,;closed=H/name,;endlog=tp' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCardTrigger_OpenEdit_Key_TooLong_Raises()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card whose key has a table and a control OnValidate, after OpenEdit, raises and the control keeps its value.
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=No;err=Validation error for Field: IdCtl,  Message = ''The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK (Select Refresh to discard errors)'';value=H;log=;rows=H/name,;closed=H/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCardTrigger_OpenEdit_Key_Same_KeepsValue()
    // CLAIM: SetValue of the value it holds on the primary key field of a stored Card whose key has a table and a control OnValidate, after OpenEdit, raises nothing and keeps the value; the log shows which OnValidate ran.
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=H;log=tp;rows=H/name,;closed=H/name,;endlog=tp' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardKeyTrigger_OpenEdit_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card whose key control has OnValidate, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardKeyTriggerHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        P.Close();
        Seen += ';closed=' + KeyRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=H;log=p;rows=H/name,;closed=H/name,;endlog=p' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardKeyTrigger_OpenEdit_Key_TooLong_Raises()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card whose key control has OnValidate, after OpenEdit, raises and the control keeps its value.
    var
        P: TestPage "TVM Stored Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardKeyTriggerHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        P.Close();
        Seen += ';closed=' + KeyRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=No;err=Validation error for Field: HostNo,  Message = ''The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK (Select Refresh to discard errors)'';value=H;log=;rows=H/name,;closed=H/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenEdit_PartKey_Other_KeepsValue()
    // CLAIM: SetValue of another value on the key field of a part row of a temporary Card with a part, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Lines.NoCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNoCtlPart(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=R1;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenEdit_PartName_Other_TakesValue()
    // CLAIM: SetValue of another value on a field outside the key of a part row of a temporary Card with a part, after OpenEdit, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Lines.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNameCtlPart(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenEdit_Name_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on a Text field outside the key of a temporary Card, after OpenEdit, raises nothing and Close raises.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardNameCtl(P, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ01234'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=ABCDEFGHIJKLMNOPQRSTUVWXYZ01234;log=;close=No/The length of the string is 31, but it must be less than or equal to 30 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ01234' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenEdit_Code_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on a Code field outside the key of a temporary Card, after OpenEdit, raises nothing and Close raises.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.CodeCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardCodeCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.CodeCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=ABCDEFGHIJK;log=;close=No/The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenView_FirstKey_Other_ShownNotSaved()
    // CLAIM: SetValue of another value on the first field of a composite key of a stored Card over a composite key, after OpenView, raises nothing, the control shows the value and no rename runs.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.K1Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK1Ctl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K1Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=K;log=;rows=H/1/name,;closed=H/1/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenView_FirstKey_TooLong_ShownNotSaved()
    // CLAIM: SetValue of a text longer than the field on the first field of a composite key of a stored Card over a composite key, after OpenView, raises nothing, the control shows the value and no rename runs.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.K1Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK1Ctl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K1Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=ABCDEFGHIJK;log=;rows=H/1/name,;closed=H/1/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenView_SecondKey_Other_ShownNotSaved()
    // CLAIM: SetValue of another value on the second field of a composite key of a stored Card over a composite key, after OpenView, raises nothing, the control shows the value and no rename runs.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.K2Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK2Ctl(P, '2'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K2Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=2;log=;rows=H/1/name,;closed=H/1/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenView_SecondKey_NotAnInteger_Raises()
    // CLAIM: SetValue of 'abc' on the second field of a composite key of a stored Card over a composite key, after OpenView, raises.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.K2Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK2Ctl(P, 'abc'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K2Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=No;err=Validation error for Field: K2Ctl,  Message = ''Your entry of ''abc'' is not an acceptable value for ''K2''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)'';value=1;log=;rows=H/1/name,;closed=H/1/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PairCard_OpenView_Name_Other_TakesValue()
    // CLAIM: SetValue of another value on a Text field outside the key of a stored Card over a composite key, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=Other;log=;rows=H/1/name,;closed=H/1/Other,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCard_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card whose key field has a table OnValidate, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=H;log=t;rows=H/name,;closed=H/name,;endlog=t' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCard_OpenView_Key_TooLong_Raises()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card whose key field has a table OnValidate, after OpenView, raises and the control keeps its value.
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=No;err=Validation error for Field: IdCtl,  Message = ''The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK (Select Refresh to discard errors)'';value=H;log=;rows=H/name,;closed=H/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCard_OpenView_Key_Same_KeepsValue()
    // CLAIM: SetValue of the value it holds on the primary key field of a stored Card whose key field has a table OnValidate, after OpenView, raises nothing and keeps the value; the log shows which OnValidate ran.
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=H;log=t;rows=H/name,;closed=H/name,;endlog=t' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCardTrigger_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card whose key has a table and a control OnValidate, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=H;log=tp;rows=H/name,;closed=H/name,;endlog=tp' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCardTrigger_OpenView_Key_TooLong_Raises()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card whose key has a table and a control OnValidate, after OpenView, raises and the control keeps its value.
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=No;err=Validation error for Field: IdCtl,  Message = ''The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK (Select Refresh to discard errors)'';value=H;log=;rows=H/name,;closed=H/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_KeyedCardTrigger_OpenView_Key_Same_KeepsValue()
    // CLAIM: SetValue of the value it holds on the primary key field of a stored Card whose key has a table and a control OnValidate, after OpenView, raises nothing and keeps the value; the log shows which OnValidate ran.
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=H;log=tp;rows=H/name,;closed=H/name,;endlog=tp' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardKeyTrigger_OpenView_Key_Other_KeepsValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card whose key control has OnValidate, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenView();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardKeyTriggerHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        P.Close();
        Seen += ';closed=' + KeyRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=Yes;err=;value=H;log=p;rows=H/name,;closed=H/name,;endlog=p' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardKeyTrigger_OpenView_Key_TooLong_Raises()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card whose key control has OnValidate, after OpenView, raises and the control keeps its value.
    var
        P: TestPage "TVM Stored Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenView();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardKeyTriggerHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        P.Close();
        Seen += ';closed=' + KeyRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=No;err=Validation error for Field: HostNo,  Message = ''The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK (Select Refresh to discard errors)'';value=H;log=;rows=H/name,;closed=H/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenView_PartKey_Other_KeepsValue()
    // CLAIM: SetValue of another value on the key field of a part row of a temporary Card with a part, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Lines.NoCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNoCtlPart(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No;ok=Yes;err=;value=R1;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenView_PartName_Other_TakesValue()
    // CLAIM: SetValue of another value on a field outside the key of a part row of a temporary Card with a part, after OpenView, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Lines.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNameCtlPart(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No;ok=Yes;err=;value=Other;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenView_Code_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on a Code field outside the key of a temporary Card, after OpenView, raises nothing and Close raises.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.CodeCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardCodeCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.CodeCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No;ok=Yes;err=;value=ABCDEFGHIJK;log=;close=No/The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        P.Close();
        Seen += ';closed=' + KeyRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=H;log=;rows=H/name,;closed=H/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_OpenEdit_Key_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary Card, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=H;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenEdit_PartKey_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the key field of a part row of a temporary Card with a part, after OpenEdit, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Lines.NoCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNoCtlPart(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=R1;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenView_PartKey_TooLong_KeepsValue()
    // CLAIM: SetValue of a text longer than the field on the key field of a part row of a temporary Card with a part, after OpenView, raises nothing and the control keeps its value.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Lines.NoCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNoCtlPart(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=No;ok=Yes;err=;value=R1;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_NewRow_Key_Other_TakesValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card, after OpenNew, raises nothing, the control shows the new value, and Close saves the row under it.
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenNew();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseStoredCard(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + KeyRows();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=K;log=;rows=H/name,;close=Yes/;closed=H/name,K/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_NewCall_Key_Other_TakesValue()
    // CLAIM: SetValue of another value on the primary key field of a stored Card, after OpenEdit and New(), raises nothing, the control shows the new value, and Close saves the row under it.
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.New();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseStoredCard(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + KeyRows();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=K;log=;rows=H/name,;close=Yes/;closed=H/name,K/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_NewRow_Key_Other_TakesValue()
    // CLAIM: SetValue of another value on the primary key field of a temporary Card, after OpenNew, raises nothing and the control shows the new value.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=K;log=;close=Yes/' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_NewRow_Key_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card, after OpenNew, raises nothing, Close raises and no row is saved.
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenNew();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseStoredCard(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + KeyRows();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=ABCDEFGHIJK;log=;rows=H/name,;close=No/The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK;closed=H/name,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_NewCall_Key_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a stored Card, after OpenEdit and New(), raises nothing, Close raises and no row is saved.
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.New();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseStoredCard(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + KeyRows();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=ABCDEFGHIJK;log=;rows=H/name,;close=No/The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK;closed=H/name,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCard_NewRow_Key_TooLong_RaisesAtClose()
    // CLAIM: SetValue of a text longer than the field on the primary key field of a temporary Card, after OpenNew, raises nothing and Close raises.
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> 'ed=Yes;ok=Yes;err=;value=ABCDEFGHIJK;log=;close=No/The length of the string is 11, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJK' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_EmptyTable_Key_Raises()
    // CLAIM: SetValue on the key of a Card opened with OpenEdit over an empty table raises that the row does not exist.
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + KeyRows();
        P.Close();
        Seen += ';closed=' + KeyRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ed=No;ok=No;err=The row does not exist on the TestPage.;value=;log=;rows=;closed=;endlog=' then
            Error('%1', Seen);
    end;

    [TryFunction]
    local procedure TrySetKeyedCardIdCtl(var P: TestPage "TVM Keyed Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetKeyedCardTriggerIdCtl(var P: TestPage "TVM Keyed Card Trigger"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetPairCardK1Ctl(var P: TestPage "TVM Pair Card"; Value: Text)
    begin
        P.K1Ctl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetPairCardK2Ctl(var P: TestPage "TVM Pair Card"; Value: Text)
    begin
        P.K2Ctl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetPairCardNameCtl(var P: TestPage "TVM Pair Card"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetStoredCardHostNo(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetStoredCardKeyTriggerHostNo(var P: TestPage "TVM Stored Card Key Trigger"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardCodeCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.CodeCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardHostNo(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardNameCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardWithPartNameCtlPart(var P: TestPage "TVM Temp Card With Part"; Value: Text)
    begin
        P.Lines.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardWithPartNoCtlPart(var P: TestPage "TVM Temp Card With Part"; Value: Text)
    begin
        P.Lines.NoCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TryCloseStoredCard(var P: TestPage "TVM Stored Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseTempCard(var P: TestPage "TVM Temp Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseTempCardWithPart(var P: TestPage "TVM Temp Card With Part")
    begin
        P.Close();
    end;

    [Test]
    procedure TestField_SetValue_TrgCard_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card with page and table triggers raises nothing and changes nothing.
    var
        P: TestPage "TVM Trg Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        TrgFill();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR0(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + TrgRows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR0(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + TrgRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name,;close=Yes/;closed=H/name,;endlog=q' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TrgCard_OpenView_Key_Other()
    // CLAIM: After OpenView, SetValue of another value on the primary key field of a stored Card with page and table triggers raises nothing and changes nothing.
    var
        P: TestPage "TVM Trg Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        TrgFill();
        P.OpenView();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR0(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + TrgRows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR0(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + TrgRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name,;close=Yes/;closed=H/name,;endlog=q' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TrgCard_OpenEdit_Key_TooLong()
    // CLAIM: After OpenEdit, SetValue of a text longer than the field on the primary key field of a stored Card with page and table triggers raises nothing and changes nothing.
    var
        P: TestPage "TVM Trg Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        TrgFill();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR0(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + TrgRows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR0(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + TrgRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name,;close=Yes/;closed=H/name,;endlog=q' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TrgCard_OpenEdit_Name_Other()
    // CLAIM: After OpenEdit, SetValue on a field outside the key of a stored Card with page and table triggers is written, and the table and page modify triggers run.
    var
        P: TestPage "TVM Trg Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        TrgFill();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR1(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + TrgRows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR0(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + TrgRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=K;log=;rows=H/name,;close=Yes/;closed=H/K,;endlog=mMq' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TrgList_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored List with page and table triggers raises nothing and changes nothing.
    var
        P: TestPage "TVM Trg List";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        TrgFill();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR2(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + TrgRows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR1(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + TrgRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name,;close=Yes/;closed=H/name,;endlog=q' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TrgExtCard_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card whose page extension has OnOpenPage and OnModifyRecord raises nothing and changes nothing.
    var
        P: TestPage "TVM Trg Extended Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        TrgFill();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR3(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + TrgRows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR2(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + TrgRows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name,;close=Yes/;closed=H/name,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InitClosedCard_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card that calls CurrPage.Editable(false) in OnInit raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Init Closed Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR4(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR3(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InitClosedCard_OpenView_Key_Other()
    // CLAIM: After OpenView, SetValue of another value on the primary key field of a stored Card that calls CurrPage.Editable(false) in OnInit raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Init Closed Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenView();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR4(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR3(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InitOpenCard_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card that calls CurrPage.Editable(true) in OnInit raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Init Open Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR5(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR4(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InitOpenCard_OpenView_Key_Other()
    // CLAIM: After OpenView, SetValue of another value on the primary key field of a stored Card that calls CurrPage.Editable(true) in OnInit raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Init Open Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenView();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR5(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR4(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_OnOpenOpenCard_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card that calls CurrPage.Editable(true) in OnOpenPage raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Open Open Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR6(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR5(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_OnOpenOpenCard_OpenView_Key_Other()
    // CLAIM: After OpenView, SetValue of another value on the primary key field of a stored Card that calls CurrPage.Editable(true) in OnOpenPage raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Open Open Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenView();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR6(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR5(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_GoToKey_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card on a row reached by GoToKey raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.GoToKey('R2');
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR7(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR6(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_GoToRecord_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card on a row reached by GoToRecord raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        Row.Get('R2');
        P.GoToRecord(Row);
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR7(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR6(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_Next_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card on a row reached by Next raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.Next();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR7(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR6(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_Last_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card on a row reached by Last raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.Last();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR7(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR6(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R3;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_Filter_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored Card on a row reached by a TestPage filter raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'R2');
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR7(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR6(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenEdit_GoToKey_Key_TooLong()
    // CLAIM: After OpenEdit, SetValue of a text longer than the field on the primary key field of a stored Card on a row reached by GoToKey raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.GoToKey('R2');
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR7(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR6(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Card_OpenView_GoToKey_Key_Other()
    // CLAIM: After OpenView, SetValue of another value on the primary key field of a stored Card on a row reached by GoToKey raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenView();
        P.GoToKey('R2');
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR7(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR6(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenEdit_GoToKey_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored List on a row reached by GoToKey raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored List";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.GoToKey('R2');
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR8(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR7(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenEdit_Next_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored List on a row reached by Next raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored List";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.Next();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR8(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR7(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenEdit_Last_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored List on a row reached by Last raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored List";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.Last();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR8(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR7(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R3;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenEdit_Filter_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a stored List on a row reached by a TestPage filter raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored List";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.FillThree(Row);
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'R2');
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR8(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR7(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R2;log=;rows=R1/////0,R2/////0,R3/////0,;close=Yes/;closed=R1/////0,R2/////0,R3/////0,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_List_OpenEdit_Key_TooLong()
    // CLAIM: After OpenEdit, SetValue of a text longer than the field on the primary key field of a stored List raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored List";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR8(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR7(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempList_OpenEdit_Key_TooLong()
    // CLAIM: After OpenEdit, SetValue of a text longer than the field on the primary key field of a temporary List raises nothing and changes nothing.
    var
        P: TestPage "TVM Temp List";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR9(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR8(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=H;log=;rows=;close=Yes/;closed=;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardPart_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a temporary ListPart on a stored Card raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card With Part";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR10(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR9(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R1;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a temporary ListPart on a temporary Card raises nothing and changes nothing.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR11(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR10(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R1;log=;rows=;close=Yes/;closed=;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardPart_OpenEdit_Key_TooLong()
    // CLAIM: After OpenEdit, SetValue of a text longer than the field on the primary key field of a temporary ListPart on a stored Card raises nothing and changes nothing.
    var
        Row: Record "TVM Row";
        P: TestPage "TVM Stored Card With Part";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        Log.Fill(Row);
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR10(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR9(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R1;log=;rows=H/name/C/T/R/1,;close=Yes/;closed=H/name/C/T/R/1,;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPart_OpenEdit_Key_TooLong()
    // CLAIM: After OpenEdit, SetValue of a text longer than the field on the primary key field of a temporary ListPart on a temporary Card raises nothing and changes nothing.
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR11(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR10(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R1;log=;rows=;close=Yes/;closed=;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_EmptyHostPart_OpenView_Key_Other()
    // CLAIM: After OpenView, SetValue of another value on the primary key field of a temporary ListPart whose host Card shows no row raises nothing and changes nothing.
    var
        P: TestPage "TVM Host May Be Empty";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        P.OpenView();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR12(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR11(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R1;log=;rows=;close=Yes/;closed=;endlog=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_EmptyHostPart_OpenEdit_Key_Other()
    // CLAIM: After OpenEdit, SetValue of another value on the primary key field of a temporary ListPart whose host Card shows no row raises nothing and changes nothing.
    var
        P: TestPage "TVM Host May Be Empty";
        Seen: Text;
    begin
        Initialize();
        TrgClear();
        P.OpenEdit();
        Log.Clear();
        ClearLastError();
        Seen := 'ok=' + Format(TrySetR12(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseR11(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'ok=Yes;err=;value=R1;log=;rows=;close=Yes/;closed=;endlog=' then
            Error('%1', Seen);
    end;

    [TryFunction]
    local procedure TrySetR0(var P: TestPage "TVM Trg Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR1(var P: TestPage "TVM Trg Card"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR2(var P: TestPage "TVM Trg List"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR3(var P: TestPage "TVM Trg Extended Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR4(var P: TestPage "TVM Init Closed Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR5(var P: TestPage "TVM Init Open Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR6(var P: TestPage "TVM Open Open Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR7(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR8(var P: TestPage "TVM Stored List"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR9(var P: TestPage "TVM Temp List"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR10(var P: TestPage "TVM Stored Card With Part"; Value: Text)
    begin
        P.Lines.NoCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR11(var P: TestPage "TVM Temp Card With Part"; Value: Text)
    begin
        P.Lines.NoCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetR12(var P: TestPage "TVM Host May Be Empty"; Value: Text)
    begin
        P.Lines.NoCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TryCloseR0(var P: TestPage "TVM Trg Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR1(var P: TestPage "TVM Trg List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR2(var P: TestPage "TVM Trg Extended Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR3(var P: TestPage "TVM Init Closed Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR4(var P: TestPage "TVM Init Open Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR5(var P: TestPage "TVM Open Open Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR6(var P: TestPage "TVM Stored Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR7(var P: TestPage "TVM Stored List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR8(var P: TestPage "TVM Temp List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR9(var P: TestPage "TVM Stored Card With Part")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR10(var P: TestPage "TVM Temp Card With Part")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseR11(var P: TestPage "TVM Host May Be Empty")
    begin
        P.Close();
    end;

    local procedure TrgClear()
    var
        Trg: Record "TVM Trg Row";
    begin
        Trg.DeleteAll();
    end;

    local procedure TrgFill()
    var
        Trg: Record "TVM Trg Row";
    begin
        Trg.Id := 'H';
        Trg.Name := 'name';
        Trg.Insert();
    end;

    local procedure TrgRows(): Text
    var
        Trg: Record "TVM Trg Row";
        Result: Text;
    begin
        if Trg.FindSet() then
            repeat
                Result += Trg.Id + '/' + Trg.Name + ',';
            until Trg.Next() = 0;
        exit(Result);
    end;
}
