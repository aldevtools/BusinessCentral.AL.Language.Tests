// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, pages, page extension, subscriber and log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a page opened with RunPageMode = Create while its part's table holds rows of the blank key.
//   Const: the part link has a const entry. Ext: the part's only trigger is in a page extension. Sub: only in a
//   subscriber. Card: a Card host with a FactBox. Rows: N none for the new values, Y some, Z the blank-key row is one
//   the const leaves out. The Card test also calls Last() and reads the values.
//   Each test asserts the whole log of host and part triggers and the stored rows.
// Not measured: a List host; a part link of another type than field and const.
// Measured on 28.5.

table 90004 "RPM PB Doc"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; "Sell-to No."; Code[10]) { } field(3; "Ship Code"; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 96007 "RPM PB Line"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Entry No."; Integer) { } field(2; "Sell-to No."; Code[10]) { } field(3; Kind; Code[10]) { } }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

codeunit 96066 "RPM PB Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;

    procedure Reset()
    begin
        Entries.Clear();
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append(' | ');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Doc(Step: Text; var Rec: Record "RPM PB Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4]', Step, Rec."No.", Rec."Sell-to No.", Rec."Ship Code"));
    end;

    procedure Line(Step: Text; var Rec: Record "RPM PB Line")
    begin
        Add(StrSubstNo('%1 [%2,%3]', Step, Rec."Sell-to No.", Rec.Kind));
    end;

    procedure Rows()
    var
        D: Record "RPM PB Doc";
        T: Text;
    begin
        if D.FindSet() then
            repeat
                T += StrSubstNo('[%1,%2,%3]', D."No.", D."Sell-to No.", D."Ship Code");
            until D.Next() = 0;
        Add('rows ' + T);
    end;
}

page 90003 "RPM PB Part"
{
    PageType = ListPart;
    SourceTable = "RPM PB Line";
    ApplicationArea = All;

    layout { area(Content) { repeater(R) { field(Kind; Rec.Kind) { } } } }

    trigger OnAfterGetCurrRecord() var Log: Codeunit "RPM PB Log"; begin Log.Line('partcur', Rec); end;
}

page 90004 "RPM PB Ext Part"
{
    PageType = ListPart;
    SourceTable = "RPM PB Line";
    ApplicationArea = All;

    layout { area(Content) { repeater(R) { field(Kind; Rec.Kind) { } } } }
}

pageextension 90001 "RPM PB Ext Part Ext" extends "RPM PB Ext Part"
{
    trigger OnAfterGetCurrRecord() var Log: Codeunit "RPM PB Log"; begin Log.Line('partcur', Rec); end;
}

page 90005 "RPM PB Sub Part"
{
    PageType = ListPart;
    SourceTable = "RPM PB Line";
    ApplicationArea = All;

    layout { area(Content) { repeater(R) { field(Kind; Rec.Kind) { } } } }
}

codeunit 96067 "RPM PB Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"RPM PB Sub Part", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure PartCur(var Rec: Record "RPM PB Line")
    var
        Log: Codeunit "RPM PB Log";
    begin
        Log.Line('partcur', Rec);
    end;
}

page 90006 "RPM PB Const"
{
    PageType = Document;
    SourceTable = "RPM PB Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Sell; Rec."Sell-to No.") { }
            field(Ship; Rec."Ship Code") { }
            part(Lines; "RPM PB Part") { SubPageLink = "Sell-to No." = field("Sell-to No."), Kind = const('one'); }
        }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PB Log";
}

page 90007 "RPM PB Ext Host"
{
    PageType = Document;
    SourceTable = "RPM PB Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Sell; Rec."Sell-to No.") { }
            field(Ship; Rec."Ship Code") { }
            part(Lines; "RPM PB Ext Part") { SubPageLink = "Sell-to No." = field("Sell-to No."); }
        }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PB Log";
}

page 90008 "RPM PB Sub Host"
{
    PageType = Document;
    SourceTable = "RPM PB Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Sell; Rec."Sell-to No.") { }
            field(Ship; Rec."Ship Code") { }
            part(Lines; "RPM PB Sub Part") { SubPageLink = "Sell-to No." = field("Sell-to No."); }
        }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PB Log";
}

page 90009 "RPM PB Card"
{
    PageType = Card;
    SourceTable = "RPM PB Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Sell; Rec."Sell-to No.") { }
            field(Ship; Rec."Ship Code") { }
        }
        area(FactBoxes) { part(Info; "RPM PB Part") { SubPageLink = "Sell-to No." = field("Sell-to No."); } }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin Log.Doc('act', Rec); end; } } }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'P1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PB Log";
}

page 90010 "RPM PB Launcher"
{
    PageType = Card;
    SourceTable = "RPM PB Line";
    ApplicationArea = All;

    layout { area(Content) { field(Kind; Rec.Kind) { } } }
    actions
    {
        area(Processing)
        {
            action(NewConst) { RunObject = page "RPM PB Const"; RunPageMode = Create; }
            action(NewExt) { RunObject = page "RPM PB Ext Host"; RunPageMode = Create; }
            action(NewSub) { RunObject = page "RPM PB Sub Host"; RunPageMode = Create; }
            action(NewCard) { RunObject = page "RPM PB Card"; RunPageMode = Create; }
        }
    }
}

codeunit 96068 "RPM Create Part Blank Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM PB Log";

    local procedure AddLine(No: Integer; Sell: Code[10]; Kind: Code[10])
    var
        L: Record "RPM PB Line";
    begin
        L."Entry No." := No;
        L."Sell-to No." := Sell;
        L.Kind := Kind;
        L.Insert();
    end;

    local procedure Seed(Rows: Text)
    var
        L: Record "RPM PB Line";
        D: Record "RPM PB Doc";
    begin
        L.DeleteAll();
        D.DeleteAll();
        D."No." := 'D1';
        D."Sell-to No." := 'P3';
        D.Insert();
        D."No." := 'D3';
        D.Insert();
        if Rows = 'Z' then
            AddLine(1, '', 'two')
        else
            AddLine(1, '', 'one');
        if Rows = 'Y' then
            AddLine(2, 'P1', 'one');
        Commit();
        Log.Reset();
    end;

    local procedure Check(Expected: Text)
    begin
        Log.Rows();
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure ConstHost(Rows: Text; Expected: Text)
    var
        Launch: TestPage "RPM PB Launcher";
        P: TestPage "RPM PB Const";
    begin
        Seed(Rows);
        Launch.OpenView();
        P.Trap();
        Launch.NewConst.Invoke();
        Log.Add('> close');
        P.Close();
        Check(Expected);
    end;

    [Test]
    procedure Const_NoRows()
    begin
        ConstHost('N', 'new [,P1,] | cur [,P1,] | partcur [,] | partcur [,] | partcur [,] | > close | rows [D1,P3,][D3,P3,] | ');
    end;

    [Test]
    procedure Const_Rows()
    begin
        ConstHost('Y', 'new [,P1,] | cur [,P1,] | partcur [P1,ONE] | > close | rows [D1,P3,][D3,P3,] | ');
    end;

    [Test]
    procedure Const_BlankRowLeftOut()
    begin
        ConstHost('Z', 'new [,P1,] | cur [,P1,] | partcur [,] | partcur [,] | partcur [,] | > close | rows [D1,P3,][D3,P3,] | ');
    end;

    [Test]
    procedure Ext_Rows()
    var
        Launch: TestPage "RPM PB Launcher";
        P: TestPage "RPM PB Ext Host";
    begin
        Seed('Y');
        Launch.OpenView();
        P.Trap();
        Launch.NewExt.Invoke();
        Log.Add('> close');
        P.Close();
        Check('new [,P1,] | cur [,P1,] | partcur [P1,ONE] | > close | rows [D1,P3,][D3,P3,] | ');
    end;

    [Test]
    procedure Sub_Rows()
    var
        Launch: TestPage "RPM PB Launcher";
        P: TestPage "RPM PB Sub Host";
    begin
        Seed('Y');
        Launch.OpenView();
        P.Trap();
        Launch.NewSub.Invoke();
        Log.Add('> close');
        P.Close();
        Check('new [,P1,] | cur [,P1,] | partcur [P1,ONE] | > close | rows [D1,P3,][D3,P3,] | ');
    end;

    [Test]
    procedure Card_Rows_LastAndValues()
    var
        Launch: TestPage "RPM PB Launcher";
        P: TestPage "RPM PB Card";
    begin
        Seed('Y');
        Launch.OpenView();
        P.Trap();
        Launch.NewCard.Invoke();
        Log.Add('> L');
        Log.Add(Format(P.Last()));
        Log.Add('> V');
        Log.Add('value ' + P.Sell.Value + ',' + P.Ship.Value);
        Log.Add('> close');
        P.Close();
        Check('new [,P1,] | cur [,P1,] | partcur [P1,ONE] | > L | No | > V | value P1, | > close | rows [D1,P3,][D3,P3,] | ');
    end;
}
