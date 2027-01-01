// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, pages, page extensions and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a save that AL code asks for in a FactBox part, and a header value followed by a header action,
//   on Page.Run and on a temporary source table. The tests are in codeunit "RPM Create Part Typed Later"
//   (RunPageModeCreatePartTypedLater.al). Each test asserts the whole log of triggers, rows read and stored values.
// Part cells: C_ = opened by a RunPageMode Create action; E_ = opened by OpenEdit on the stored document.
//   Get, Save, UpdT, Upd, UpdF = the OnValidate of the typed part field: nothing, SaveRecord, Update(true), Update(), Update(false).
//   CL = Close, NX = Next then Close. N = a pending edit of Name, then another control of the part or of the host.
// Document cells: a typed header value, then a header action. R_ = Page.Run(Id, Rec); T_ = Page.Run(Id, TempRec);
//   C_ = Create action; E_ = OpenEdit; P_ = Page.Run(Id). Plain = no OnModifyRecord; Mod / ModF = it returns true / false;
//   Ext / ExtF = the same trigger on a page extension; T* = the same pages on a temporary source table.
// Measured on 28.5.

table 95550 "RPM PS Doc"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Ship; Code[10]) { }
        field(3; PartKey; Code[10]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "RPM PS Log";
    begin
        Log.Add(StrSubstNo('t.mod[%1]', Ship));
    end;
}

table 95551 "RPM PS Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; PartKey; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Name; Text[30]) { }
        field(4; Extra; Text[30]) { }
    }
    keys { key(PK; PartKey, "Line No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "RPM PS Log";
    begin
        Log.Add(StrSubstNo('r.mod[%1,%2,%3]', "Line No.", Name, Extra));
    end;
}

codeunit 95550 "RPM PS Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    // What the table holds for line 1, read by code.
    procedure Row(Step: Text)
    var
        R: Record "RPM PS Row";
    begin
        R.Get('P1', 1);
        Add(StrSubstNo('%1{%2,%3}', Step, R.Name, R.Extra));
    end;

    procedure Doc(Step: Text)
    var
        D: Record "RPM PS Doc";
    begin
        if D.Get('D1') then
            Add(StrSubstNo('%1{%2}', Step, D.Ship))
        else
            Add(Step + '{none}');
    end;

    // A host action: Rec, the database row, and the row of the page's own temporary table.
    procedure Act(var Rec: Record "RPM PS Doc")
    var
        D: Record "RPM PS Doc";
        T: Record "RPM PS Doc" temporary;
    begin
        Add(StrSubstNo('act[rec=%1]', Rec.Ship));
        if D.Get(Rec."No.") then
            Add(StrSubstNo('db{%1}', D.Ship))
        else
            Add('db{none}');
        if Rec.IsTemporary() then begin
            T.Copy(Rec, true);
            if T.Get(Rec."No.") then
                Add(StrSubstNo('tmp{%1}', T.Ship))
            else
                Add('tmp{none}');
        end;
    end;
}

page 95550 "RPM PS Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "RPM PS Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
                field(Extra; Rec.Extra) { }
                field(NameGet; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        Log.Row('v');
                    end;
                }
                field(NameSave; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        Log.Row('v');
                    end;
                }
                field(NameUpdT; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        CurrPage.Update(true);
                        Log.Row('v');
                    end;
                }
                field(NameUpd; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        CurrPage.Update();
                        Log.Row('v');
                    end;
                }
                field(NameUpdF; Rec.Name)
                {
                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                        Log.Row('v');
                    end;
                }
                field(ExtraSave; Rec.Extra)
                {
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        Log.Row('v');
                    end;
                }
                field(ExtraGet; Rec.Extra)
                {
                    trigger OnValidate()
                    begin
                        Log.Row('v');
                    end;
                }
                field(NameLookup; Rec.Name)
                {
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Log.Row('lk');
                        exit(false);
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Row('ae');
                    end;
                }
                field(NameDrill; Rec.Name)
                {
                    trigger OnDrillDown()
                    begin
                        Log.Row('dd');
                    end;
                }
            }
            field(PageVar; PageVar)
            {
                trigger OnValidate()
                begin
                    Log.Row('v');
                end;
            }
            field(PageVarSave; PageVar)
            {
                trigger OnValidate()
                begin
                    CurrPage.SaveRecord();
                    Log.Row('v');
                end;
            }
            field(PageVarUpdT; PageVar)
            {
                trigger OnValidate()
                begin
                    CurrPage.Update(true);
                    Log.Row('v');
                end;
            }
            field(PageVarUpdF; PageVar)
            {
                trigger OnValidate()
                begin
                    CurrPage.Update(false);
                    Log.Row('v');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add(StrSubstNo('p.mod[%1,%2>%3]', Rec."Line No.", xRec.Name, Rec.Name));
        exit(true);
    end;

    var
        Log: Codeunit "RPM PS Log";
        PageVar: Text[30];
}

// The host of the part cells.
page 95551 "RPM PS Host"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
            field(ShipUpdT; Rec.Ship)
            {
                trigger OnValidate()
                begin
                    CurrPage.Update(true);
                    Log.Row('v');
                end;
            }
            field(ShipPartSave; Rec.Ship)
            {
                trigger OnValidate()
                begin
                    CurrPage.Info.Page.SaveRecord();
                    Log.Row('v');
                end;
            }
            field(ShipPartUpdT; Rec.Ship)
            {
                trigger OnValidate()
                begin
                    CurrPage.Info.Page.Update(true);
                    Log.Row('v');
                end;
            }
            field(ShipPartUpdF; Rec.Ship)
            {
                trigger OnValidate()
                begin
                    CurrPage.Info.Page.Update(false);
                    Log.Row('v');
                end;
            }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.PartKey := 'P1';
    end;

    var
        Log: Codeunit "RPM PS Log";
}

page 95552 "RPM PS Launcher"
{
    PageType = Card;
    ApplicationArea = All;

    actions
    {
        area(Processing)
        {
            action(NewHost) { RunObject = page "RPM PS Host"; RunPageMode = Create; }
            action(NewPlain) { RunObject = page "RPM PS Plain"; RunPageMode = Create; }
            action(NewMod) { RunObject = page "RPM PS Mod"; RunPageMode = Create; }
            action(NewModF) { RunObject = page "RPM PS ModF"; RunPageMode = Create; }
            action(NewExt) { RunObject = page "RPM PS Ext"; RunPageMode = Create; }
            action(NewExtF) { RunObject = page "RPM PS ExtF"; RunPageMode = Create; }
            action(NewTPlain) { RunObject = page "RPM PS TPlain"; RunPageMode = Create; }
            action(NewTMod) { RunObject = page "RPM PS TMod"; RunPageMode = Create; }
            action(NewTModF) { RunObject = page "RPM PS TModF"; RunPageMode = Create; }
        }
    }
}

// The Document pages: a FactBox part and OnAfterGetCurrRecord on every one.
page 95553 "RPM PS Plain"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                trigger OnAction()
                begin
                    Log.Act(Rec);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        Log: Codeunit "RPM PS Log";
}

page 95554 "RPM PS Mod"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                trigger OnAction()
                begin
                    Log.Act(Rec);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add(StrSubstNo('h.mod[%1]', Rec.Ship));
        exit(true);
    end;

    var
        Log: Codeunit "RPM PS Log";
}

page 95555 "RPM PS ModF"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                trigger OnAction()
                begin
                    Log.Act(Rec);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add(StrSubstNo('h.mod[%1]', Rec.Ship));
        exit(false);
    end;

    var
        Log: Codeunit "RPM PS Log";
}

page 95556 "RPM PS Ext"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                trigger OnAction()
                begin
                    Log.Act(Rec);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        Log: Codeunit "RPM PS Log";
}

pageextension 95550 "RPM PS Ext Ext" extends "RPM PS Ext"
{
    trigger OnModifyRecord(): Boolean
    begin
        XLog.Add(StrSubstNo('x.mod[%1]', Rec.Ship));
        exit(true);
    end;

    var
        XLog: Codeunit "RPM PS Log";
}

page 95557 "RPM PS ExtF"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                trigger OnAction()
                begin
                    Log.Act(Rec);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        Log: Codeunit "RPM PS Log";
}

pageextension 95551 "RPM PS ExtF Ext" extends "RPM PS ExtF"
{
    trigger OnModifyRecord(): Boolean
    begin
        XLog.Add(StrSubstNo('x.mod[%1]', Rec.Ship));
        exit(false);
    end;

    var
        XLog: Codeunit "RPM PS Log";
}

page 95558 "RPM PS TPlain"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                trigger OnAction()
                begin
                    Log.Act(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."No." := 'D1';
        Rec.PartKey := 'P1';
        if Rec.Insert() then;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        Log: Codeunit "RPM PS Log";
}

page 95559 "RPM PS TMod"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                trigger OnAction()
                begin
                    Log.Act(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."No." := 'D1';
        Rec.PartKey := 'P1';
        if Rec.Insert() then;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add(StrSubstNo('h.mod[%1]', Rec.Ship));
        exit(true);
    end;

    var
        Log: Codeunit "RPM PS Log";
}

page 95560 "RPM PS TModF"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM PS Doc";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Ship; Rec.Ship) { }
        }
        area(FactBoxes)
        {
            part(Info; "RPM PS Part") { SubPageLink = PartKey = field(PartKey); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                trigger OnAction()
                begin
                    Log.Act(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."No." := 'D1';
        Rec.PartKey := 'P1';
        if Rec.Insert() then;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add(StrSubstNo('h.mod[%1]', Rec.Ship));
        exit(false);
    end;

    var
        Log: Codeunit "RPM PS Log";
}
