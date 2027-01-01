// Fixtures of R12473HookTests.al: a table whose modify code raises on demand, a card and a list on it, and a second page with an action.
codeunit 99980 "RVQ HP Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        KindNo: Integer;
        Armed: Boolean;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() R: Text
    begin
        R := '[' + Entries + ']';
        Entries := '';
    end;

    procedure Arm(Kind: Integer)
    begin
        KindNo := Kind;
        Armed := true;
        Entries := '';
    end;

    // The hook of this kind raises, once.
    procedure Fire(Kind: Integer): Boolean
    begin
        if Armed and (Kind = KindNo) then begin
            Armed := false;
            exit(true);
        end;
        exit(false);
    end;

    procedure Stored(): Text
    var
        Row: Record "RVQ H";
    begin
        if not Row.Get(10000) then
            exit('<none>');
        exit(Row.Description);
    end;
}

table 99869 "RVQ H"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Description; Text[30]) { }
        field(3; Checked; Text[30])
        {
            trigger OnValidate()
            begin
                if Checked = 'BAD' then
                    Error('validate raised');
            end;
        }
    }
    keys { key(PK; "Line No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "RVQ HP Log";
    begin
        Log.Add('OnModify(st=' + Log.Stored() + ')');
        if Log.Fire(1) then
            Error('table raised');
        if Log.Fire(3) then
            Validate(Checked, 'BAD');
        if Log.Fire(7) then
            TestField(Checked);
        if Log.Fire(8) then
            Error('');
    end;
}

tableextension 99989 "RVQ H Ext" extends "RVQ H"
{
    trigger OnAfterModify()
    var
        Log: Codeunit "RVQ HP Log";
    begin
        Log.Add('extAfter(st=' + Log.Stored() + ')');
        if Log.Fire(6) then
            Error('extension after raised');
    end;
}

codeunit 99981 "RVQ H Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"RVQ H", 'OnBeforeModifyEvent', '', false, false)]
    local procedure Before(var Rec: Record "RVQ H")
    var
        Log: Codeunit "RVQ HP Log";
    begin
        if Rec.IsTemporary() then
            exit;
        Log.Add('subBefore');
        if Log.Fire(5) then
            Error('subscriber raised');
    end;
}

page 99911 "RVQ HP Card"
{
    PageType = Card;
    SourceTable = "RVQ H";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "RVQ HP Log";
    begin
        Log.Add('OnModifyRecord');
        if Log.Fire(2) then
            Error('page raised');
        if Log.Fire(4) then
            Rec.Validate(Checked, 'BAD');
        exit(true);
    end;
}

page 99912 "RVQ H List"
{
    PageType = List;
    SourceTable = "RVQ H";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { repeater(Rows) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } } }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "RVQ HP Log";
    begin
        Log.Add('OnModifyRecord');
        if Log.Fire(2) then
            Error('page raised');
        if Log.Fire(4) then
            Rec.Validate(Checked, 'BAD');
        exit(true);
    end;
}

table 99870 "RVQ H W Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

page 99913 "RVQ H W"
{
    PageType = Card;
    SourceTable = "RVQ H W Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { field("Line No."; Rec."Line No.") { } } }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "RVQ HP Log";
                begin
                    Log.Add('ACTION(st=' + Log.Stored() + ')');
                end;
            }
        }
    }
}
