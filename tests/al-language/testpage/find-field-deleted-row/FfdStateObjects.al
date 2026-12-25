// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope
// Fixtures used: LT FFD Row (68003), LT FFD List (68000), LT FFD Card (68001) and the objects of FfdStateObjects.al
// Probe: written against a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Claim: the same misses on other page states: page extensions with row triggers, Editable or InsertAllowed false,
// a temporary source, a new record, a part, and a row that was renamed.

codeunit 68008 "LT FFD Log"
{
    SingleInstance = true;
    var
        T: Text;

    procedure Reset()
    begin
        T := '';
    end;

    procedure Add(S: Text)
    begin
        T += S + ';';
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;
}

page 68002 "LT FFD XList"
{
    PageType = List;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
}

page 68003 "LT FFD XCard"
{
    PageType = Card;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }
}

page 68004 "LT FFD RList"
{
    PageType = List;
    SourceTable = "LT FFD Row";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
}

page 68005 "LT FFD RCard"
{
    PageType = Card;
    SourceTable = "LT FFD Row";
    Editable = false;
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }
}

page 68006 "LT FFD NList"
{
    PageType = List;
    SourceTable = "LT FFD Row";
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }
}

page 68007 "LT FFD NCard"
{
    PageType = Card;
    SourceTable = "LT FFD Row";
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }
}

page 68008 "LT FFD TCard"
{
    PageType = Card;
    SourceTable = "LT FFD Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }
}

page 68009 "LT FFD Part"
{
    PageType = CardPart;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }
}

page 68010 "LT FFD TPart"
{
    PageType = CardPart;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
        }
    }
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT FFD Log";
    begin
        Log.Add('PG:' + Rec."Code" + '/' + Rec.Descr);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT FFD Log";
    begin
        Log.Add('PC:' + Rec."Code" + '/' + Rec.Descr);
    end;
}

page 68011 "LT FFD PartCard"
{
    PageType = Card;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Sub; "LT FFD Part") { ApplicationArea = All; }
        }
    }
}

page 68015 "LT FFD TPartCard"
{
    PageType = Card;
    SourceTable = "LT FFD Row";
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Sub; "LT FFD TPart") { ApplicationArea = All; }
        }
    }
}

pageextension 68000 "LT FFD XList Ext" extends "LT FFD XList"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT FFD Log";
    begin
        Log.Add('XG:' + Rec."Code" + '/' + Rec.Descr);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT FFD Log";
    begin
        Log.Add('XC:' + Rec."Code" + '/' + Rec.Descr);
    end;
}

pageextension 68001 "LT FFD XCard Ext" extends "LT FFD XCard"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT FFD Log";
    begin
        Log.Add('XG:' + Rec."Code" + '/' + Rec.Descr);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT FFD Log";
    begin
        Log.Add('XC:' + Rec."Code" + '/' + Rec.Descr);
    end;
}

