// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Do triggers and event subscribers of a modal Card page change what Enabled() of the built-in OK and Cancel answers?
// Every page has one thing (a page, table, field or page extension trigger, an event subscriber, or a property) that the
// page "Ctl" does not have. Every test runs one page six times: Page.RunModal with Rec (S), a Page variable without (V) and
// with LookupMode(true) (L), with two rows and with none. In the handler it asks Enabled() of OK and Cancel (a:), then
// after changing a row (b:) and after inserting one (c:) where the page is editable. "Triggers" lists what ran.
// The Ctl test is the control; a test that expects LikeControl() saw the same answers.
// local object: the page, table and subscriber shapes are what the test checks
// BC versions: 27, 28, 29

table 67012 "PGA BT C Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30])
        {
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 67013 "PGA BT C RowTIns"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30])
        {
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('TIns');
    end;
}

table 67015 "PGA BT C RowTMod"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30])
        {
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
    trigger OnModify()
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('TMod');
    end;
}

table 67016 "PGA BT C RowTVal"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30])
        {
    trigger OnValidate()
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('TVal');
    end;
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 67017 "PGA BT C RowETIns"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30])
        {
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 67018 "PGA BT C RowETVal"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30])
        {
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 67044 "PGA BT C Ctl"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67045 "PGA BT C POpen"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('POpen');
    end;
}

page 67046 "PGA BT C PFind"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PFind'); exit(Rec.Find(Which));
    end;
}

page 67047 "PGA BT C PFindF"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PFindF'); exit(false);
    end;
}

page 67048 "PGA BT C PNext"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PNext'); exit(Rec.Next(Steps));
    end;
}

page 67049 "PGA BT C PGet"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PGet');
    end;
}

page 67050 "PGA BT C PCurr"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PCurr');
    end;
}

page 67051 "PGA BT C PNew"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PNew');
    end;
}

page 67052 "PGA BT C PIns"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PIns'); exit(true);
    end;
}

page 67053 "PGA BT C PMod"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PMod'); exit(true);
    end;
}

page 67054 "PGA BT C PDel"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PDel'); exit(true);
    end;
}

page 67055 "PGA BT C PClose"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('PClose'); exit(true);
    end;
}

page 67056 "PGA BT C TIns"
{
    PageType = Card;
    SourceTable = "PGA BT C RowTIns";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67057 "PGA BT C TMod"
{
    PageType = Card;
    SourceTable = "PGA BT C RowTMod";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67058 "PGA BT C TVal"
{
    PageType = Card;
    SourceTable = "PGA BT C RowTVal";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67059 "PGA BT C XOpen"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

pageextension 67006 "PGA BT C XOpen Ext" extends "PGA BT C XOpen"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('XOpen');
    end;
}

page 67060 "PGA BT C XGet"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

pageextension 67007 "PGA BT C XGet Ext" extends "PGA BT C XGet"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('XGet');
    end;
}

page 67061 "PGA BT C EPOpen"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67062 "PGA BT C EPGet"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67063 "PGA BT C ETIns"
{
    PageType = Card;
    SourceTable = "PGA BT C RowETIns";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67064 "PGA BT C ETVal"
{
    PageType = Card;
    SourceTable = "PGA BT C RowETVal";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67065 "PGA BT C NoIns"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67066 "PGA BT C NoMod"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    ModifyAllowed = false;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67067 "PGA BT C NoDel"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    DeleteAllowed = false;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67069 "PGA BT C View"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    SourceTableView = sorting("Code") order(descending);
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67070 "PGA BT C NoEdit"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    Editable = false;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67071 "PGA BT C CurrNoEdit"
{
    PageType = Card;
    SourceTable = "PGA BT C Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

codeunit 67021 "PGA BT C Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Out: Text;
        Trg: Text;
        RowsN: Integer;

    local procedure LikeControl(): Text
    begin
        exit('[S2] a:true,true b:true,true c:true,true ; [V2] a:true,TestActionNotFound b:true,TestActionNotFound c:true,TestActionNotFound ; [L2] a:true,true b:true,true c:true,true ; [S0] a:TestActionNotFound,true c:true,true ; [V0] a:true,TestActionNotFound c:true,TestActionNotFound ; [L0] a:TestActionNotFound,true c:true,true ; ');
    end;

    [Test]
    [HandlerFunctions('HCtl')]
    procedure V_Ctl()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C Ctl";
        Pg2: Page "PGA BT C Ctl";
        Pg4: Page "PGA BT C Ctl";
        Pg5: Page "PGA BT C Ctl";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartCtl(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C Ctl", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartCtl(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartCtl(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartCtl(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C Ctl", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartCtl(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartCtl(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=;V2=;L2=;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartCtl(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPOpen')]
    procedure V_POpen()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C POpen";
        Pg2: Page "PGA BT C POpen";
        Pg4: Page "PGA BT C POpen";
        Pg5: Page "PGA BT C POpen";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPOpen(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C POpen", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPOpen(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPOpen(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPOpen(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C POpen", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPOpen(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPOpen(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=POpen+;V2=POpen+;L2=POpen+;S0=POpen+;V0=POpen+;L0=POpen+;');
        Observer.Verify();

    end;

    local procedure StartPOpen(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPFind')]
    procedure V_PFind()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PFind";
        Pg2: Page "PGA BT C PFind";
        Pg4: Page "PGA BT C PFind";
        Pg5: Page "PGA BT C PFind";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPFind(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PFind", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPFind(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPFind(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPFind(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PFind", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPFind(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPFind(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=PFind+;V2=PFind+;L2=PFind+;S0=PFind+;V0=PFind+;L0=PFind+;');
        Observer.Verify();

    end;

    local procedure StartPFind(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPFindF')]
    procedure V_PFindF()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PFindF";
        Pg2: Page "PGA BT C PFindF";
        Pg4: Page "PGA BT C PFindF";
        Pg5: Page "PGA BT C PFindF";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPFindF(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PFindF", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPFindF(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPFindF(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPFindF(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PFindF", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPFindF(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPFindF(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', '[S2] a:TestActionNotFound,true ; [V2] a:true,TestActionNotFound ; [L2] a:TestActionNotFound,true ; [S0] a:TestActionNotFound,true ; [V0] a:true,TestActionNotFound ; [L0] a:TestActionNotFound,true ; ');
        Observer.Expect('Triggers', 'S2=PFindF+;V2=PFindF+;L2=PFindF+;S0=PFindF+;V0=PFindF+;L0=PFindF+;');
        Observer.Verify();

    end;

    local procedure StartPFindF(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPNext')]
    procedure V_PNext()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PNext";
        Pg2: Page "PGA BT C PNext";
        Pg4: Page "PGA BT C PNext";
        Pg5: Page "PGA BT C PNext";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPNext(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PNext", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPNext(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPNext(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPNext(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PNext", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPNext(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPNext(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=PNext+;V2=PNext+;L2=PNext+;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartPNext(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPGet')]
    procedure V_PGet()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PGet";
        Pg2: Page "PGA BT C PGet";
        Pg4: Page "PGA BT C PGet";
        Pg5: Page "PGA BT C PGet";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPGet(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PGet", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPGet(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPGet(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPGet(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PGet", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPGet(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPGet(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=PGet+;V2=PGet+;L2=PGet+;S0=PGet+;V0=PGet+;L0=PGet+;');
        Observer.Verify();

    end;

    local procedure StartPGet(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPCurr')]
    procedure V_PCurr()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PCurr";
        Pg2: Page "PGA BT C PCurr";
        Pg4: Page "PGA BT C PCurr";
        Pg5: Page "PGA BT C PCurr";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPCurr(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PCurr", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPCurr(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPCurr(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPCurr(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PCurr", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPCurr(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPCurr(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=PCurr+;V2=PCurr+;L2=PCurr+;S0=PCurr+;V0=PCurr+;L0=PCurr+;');
        Observer.Verify();

    end;

    local procedure StartPCurr(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPNew')]
    procedure V_PNew()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PNew";
        Pg2: Page "PGA BT C PNew";
        Pg4: Page "PGA BT C PNew";
        Pg5: Page "PGA BT C PNew";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPNew(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PNew", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPNew(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPNew(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPNew(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PNew", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPNew(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPNew(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=PNew+;V2=PNew+;L2=PNew+;S0=PNew+;V0=PNew+;L0=PNew+;');
        Observer.Verify();

    end;

    local procedure StartPNew(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPIns')]
    procedure V_PIns()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PIns";
        Pg2: Page "PGA BT C PIns";
        Pg4: Page "PGA BT C PIns";
        Pg5: Page "PGA BT C PIns";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPIns(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PIns", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPIns(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPIns(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPIns(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PIns", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPIns(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPIns(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=PIns+;V2=PIns+;L2=PIns+;S0=PIns+;V0=PIns+;L0=PIns+;');
        Observer.Verify();

    end;

    local procedure StartPIns(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPMod')]
    procedure V_PMod()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PMod";
        Pg2: Page "PGA BT C PMod";
        Pg4: Page "PGA BT C PMod";
        Pg5: Page "PGA BT C PMod";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPMod(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PMod", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPMod(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPMod(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPMod(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PMod", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPMod(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPMod(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=PMod+;V2=PMod+;L2=PMod+;S0=PMod+;V0=PMod+;L0=PMod+;');
        Observer.Verify();

    end;

    local procedure StartPMod(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPDel')]
    procedure V_PDel()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PDel";
        Pg2: Page "PGA BT C PDel";
        Pg4: Page "PGA BT C PDel";
        Pg5: Page "PGA BT C PDel";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPDel(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PDel", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPDel(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPDel(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPDel(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PDel", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPDel(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPDel(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=;V2=;L2=;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartPDel(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HPClose')]
    procedure V_PClose()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C PClose";
        Pg2: Page "PGA BT C PClose";
        Pg4: Page "PGA BT C PClose";
        Pg5: Page "PGA BT C PClose";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPClose(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C PClose", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartPClose(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartPClose(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartPClose(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C PClose", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartPClose(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartPClose(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=PClose+;V2=PClose+;L2=PClose+;S0=PClose+;V0=PClose+;L0=PClose+;');
        Observer.Verify();

    end;

    local procedure StartPClose(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HTIns')]
    procedure V_TIns()
    var
        Row: Record "PGA BT C RowTIns";
        Pg1: Page "PGA BT C TIns";
        Pg2: Page "PGA BT C TIns";
        Pg4: Page "PGA BT C TIns";
        Pg5: Page "PGA BT C TIns";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartTIns(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C TIns", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartTIns(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartTIns(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartTIns(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C TIns", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartTIns(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartTIns(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=TIns+;V2=TIns+;L2=TIns+;S0=TIns+;V0=TIns+;L0=TIns+;');
        Observer.Verify();

    end;

    local procedure StartTIns(Rows: Integer; Name: Text; var Row: Record "PGA BT C RowTIns")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HTMod')]
    procedure V_TMod()
    var
        Row: Record "PGA BT C RowTMod";
        Pg1: Page "PGA BT C TMod";
        Pg2: Page "PGA BT C TMod";
        Pg4: Page "PGA BT C TMod";
        Pg5: Page "PGA BT C TMod";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartTMod(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C TMod", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartTMod(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartTMod(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartTMod(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C TMod", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartTMod(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartTMod(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=TMod+;V2=TMod+;L2=TMod+;S0=TMod+;V0=TMod+;L0=TMod+;');
        Observer.Verify();

    end;

    local procedure StartTMod(Rows: Integer; Name: Text; var Row: Record "PGA BT C RowTMod")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HTVal')]
    procedure V_TVal()
    var
        Row: Record "PGA BT C RowTVal";
        Pg1: Page "PGA BT C TVal";
        Pg2: Page "PGA BT C TVal";
        Pg4: Page "PGA BT C TVal";
        Pg5: Page "PGA BT C TVal";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartTVal(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C TVal", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartTVal(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartTVal(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartTVal(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C TVal", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartTVal(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartTVal(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=TVal+;V2=TVal+;L2=TVal+;S0=TVal+;V0=TVal+;L0=TVal+;');
        Observer.Verify();

    end;

    local procedure StartTVal(Rows: Integer; Name: Text; var Row: Record "PGA BT C RowTVal")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HXOpen')]
    procedure V_XOpen()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C XOpen";
        Pg2: Page "PGA BT C XOpen";
        Pg4: Page "PGA BT C XOpen";
        Pg5: Page "PGA BT C XOpen";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartXOpen(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C XOpen", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartXOpen(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartXOpen(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartXOpen(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C XOpen", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartXOpen(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartXOpen(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=XOpen+;V2=XOpen+;L2=XOpen+;S0=XOpen+;V0=XOpen+;L0=XOpen+;');
        Observer.Verify();

    end;

    local procedure StartXOpen(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HXGet')]
    procedure V_XGet()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C XGet";
        Pg2: Page "PGA BT C XGet";
        Pg4: Page "PGA BT C XGet";
        Pg5: Page "PGA BT C XGet";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartXGet(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C XGet", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartXGet(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartXGet(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartXGet(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C XGet", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartXGet(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartXGet(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=XGet+;V2=XGet+;L2=XGet+;S0=XGet+;V0=XGet+;L0=XGet+;');
        Observer.Verify();

    end;

    local procedure StartXGet(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HEPOpen')]
    procedure V_EPOpen()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C EPOpen";
        Pg2: Page "PGA BT C EPOpen";
        Pg4: Page "PGA BT C EPOpen";
        Pg5: Page "PGA BT C EPOpen";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartEPOpen(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C EPOpen", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartEPOpen(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartEPOpen(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartEPOpen(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C EPOpen", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartEPOpen(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartEPOpen(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=EPOpen+;V2=EPOpen+;L2=EPOpen+;S0=EPOpen+;V0=EPOpen+;L0=EPOpen+;');
        Observer.Verify();

    end;

    local procedure StartEPOpen(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HEPGet')]
    procedure V_EPGet()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C EPGet";
        Pg2: Page "PGA BT C EPGet";
        Pg4: Page "PGA BT C EPGet";
        Pg5: Page "PGA BT C EPGet";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartEPGet(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C EPGet", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartEPGet(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartEPGet(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartEPGet(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C EPGet", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartEPGet(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartEPGet(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=EPGet+;V2=EPGet+;L2=EPGet+;S0=EPGet+;V0=EPGet+;L0=EPGet+;');
        Observer.Verify();

    end;

    local procedure StartEPGet(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HETIns')]
    procedure V_ETIns()
    var
        Row: Record "PGA BT C RowETIns";
        Pg1: Page "PGA BT C ETIns";
        Pg2: Page "PGA BT C ETIns";
        Pg4: Page "PGA BT C ETIns";
        Pg5: Page "PGA BT C ETIns";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartETIns(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C ETIns", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartETIns(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartETIns(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartETIns(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C ETIns", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartETIns(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartETIns(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=ETIns+;V2=ETIns+;L2=ETIns+;S0=ETIns+;V0=ETIns+;L0=ETIns+;');
        Observer.Verify();

    end;

    local procedure StartETIns(Rows: Integer; Name: Text; var Row: Record "PGA BT C RowETIns")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HETVal')]
    procedure V_ETVal()
    var
        Row: Record "PGA BT C RowETVal";
        Pg1: Page "PGA BT C ETVal";
        Pg2: Page "PGA BT C ETVal";
        Pg4: Page "PGA BT C ETVal";
        Pg5: Page "PGA BT C ETVal";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartETVal(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C ETVal", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartETVal(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartETVal(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartETVal(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C ETVal", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartETVal(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartETVal(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=ETVal+;V2=ETVal+;L2=ETVal+;S0=ETVal+;V0=ETVal+;L0=ETVal+;');
        Observer.Verify();

    end;

    local procedure StartETVal(Rows: Integer; Name: Text; var Row: Record "PGA BT C RowETVal")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HNoIns')]
    procedure V_NoIns()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C NoIns";
        Pg2: Page "PGA BT C NoIns";
        Pg4: Page "PGA BT C NoIns";
        Pg5: Page "PGA BT C NoIns";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartNoIns(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C NoIns", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartNoIns(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartNoIns(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartNoIns(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C NoIns", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartNoIns(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartNoIns(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', '[S2] a:true,true b:true,true ; [V2] a:true,TestActionNotFound b:true,TestActionNotFound ; [L2] a:true,true b:true,true ; [S0] a:TestActionNotFound,true ; [V0] a:true,TestActionNotFound ; [L0] a:TestActionNotFound,true ; ');
        Observer.Expect('Triggers', 'S2=;V2=;L2=;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartNoIns(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HNoMod')]
    procedure V_NoMod()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C NoMod";
        Pg2: Page "PGA BT C NoMod";
        Pg4: Page "PGA BT C NoMod";
        Pg5: Page "PGA BT C NoMod";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartNoMod(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C NoMod", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartNoMod(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartNoMod(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartNoMod(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C NoMod", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartNoMod(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartNoMod(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', '[S2] a:true,true c:true,true ; [V2] a:true,TestActionNotFound c:true,TestActionNotFound ; [L2] a:true,true c:true,true ; [S0] a:TestActionNotFound,true c:true,true ; [V0] a:true,TestActionNotFound c:true,TestActionNotFound ; [L0] a:TestActionNotFound,true c:true,true ; ');
        Observer.Expect('Triggers', 'S2=;V2=;L2=;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartNoMod(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HNoDel')]
    procedure V_NoDel()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C NoDel";
        Pg2: Page "PGA BT C NoDel";
        Pg4: Page "PGA BT C NoDel";
        Pg5: Page "PGA BT C NoDel";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartNoDel(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C NoDel", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartNoDel(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartNoDel(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartNoDel(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C NoDel", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartNoDel(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartNoDel(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=;V2=;L2=;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartNoDel(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HView')]
    procedure V_View()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C View";
        Pg2: Page "PGA BT C View";
        Pg4: Page "PGA BT C View";
        Pg5: Page "PGA BT C View";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartView(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C View", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartView(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartView(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartView(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C View", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartView(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartView(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=;V2=;L2=;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartView(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HNoEdit')]
    procedure V_NoEdit()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C NoEdit";
        Pg2: Page "PGA BT C NoEdit";
        Pg4: Page "PGA BT C NoEdit";
        Pg5: Page "PGA BT C NoEdit";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartNoEdit(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C NoEdit", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartNoEdit(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartNoEdit(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartNoEdit(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C NoEdit", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartNoEdit(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartNoEdit(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', '[S2] a:true,true ; [V2] a:true,TestActionNotFound ; [L2] a:true,true ; [S0] a:TestActionNotFound,true ; [V0] a:true,TestActionNotFound ; [L0] a:TestActionNotFound,true ; ');
        Observer.Expect('Triggers', 'S2=;V2=;L2=;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartNoEdit(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [Test]
    [HandlerFunctions('HCurrNoEdit')]
    procedure V_CurrNoEdit()
    var
        Row: Record "PGA BT C Row";
        Pg1: Page "PGA BT C CurrNoEdit";
        Pg2: Page "PGA BT C CurrNoEdit";
        Pg4: Page "PGA BT C CurrNoEdit";
        Pg5: Page "PGA BT C CurrNoEdit";
        Log: Codeunit "PGA BT C Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartCurrNoEdit(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT C CurrNoEdit", Row);
        Out += '; ';
        Trg += 'S2=' + Log.Get() + ';';
        StartCurrNoEdit(2, 'V2', Row);
        Act := Pg1.RunModal();
        Out += '; ';
        Trg += 'V2=' + Log.Get() + ';';
        StartCurrNoEdit(2, 'L2', Row);
        Pg2.LookupMode(true);
        Act := Pg2.RunModal();
        Out += '; ';
        Trg += 'L2=' + Log.Get() + ';';
        StartCurrNoEdit(0, 'S0', Row);
        Act := Page.RunModal(Page::"PGA BT C CurrNoEdit", Row);
        Out += '; ';
        Trg += 'S0=' + Log.Get() + ';';
        StartCurrNoEdit(0, 'V0', Row);
        Act := Pg4.RunModal();
        Out += '; ';
        Trg += 'V0=' + Log.Get() + ';';
        StartCurrNoEdit(0, 'L0', Row);
        Pg5.LookupMode(true);
        Act := Pg5.RunModal();
        Out += '; ';
        Trg += 'L0=' + Log.Get() + ';';
        Observer.Observe('Answers', Out);
        Observer.Observe('Triggers', Trg);
        Observer.Expect('Answers', LikeControl());
        Observer.Expect('Triggers', 'S2=;V2=;L2=;S0=;V0=;L0=;');
        Observer.Verify();

    end;

    local procedure StartCurrNoEdit(Rows: Integer; Name: Text; var Row: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        Log.Reset();
        RowsN := Rows;
        Out += '[' + Name + '] ';
    end;

    [ModalPageHandler]
    procedure HCtl(var P: TestPage "PGA BT C Ctl")
    begin
        AskCtl(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskCtl(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskCtl(P, 'c');
        end;
    end;

    local procedure AskCtl(var P: TestPage "PGA BT C Ctl"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKCtl(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCACtl(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKCtl(var P: TestPage "PGA BT C Ctl"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCACtl(var P: TestPage "PGA BT C Ctl"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPOpen(var P: TestPage "PGA BT C POpen")
    begin
        AskPOpen(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPOpen(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPOpen(P, 'c');
        end;
    end;

    local procedure AskPOpen(var P: TestPage "PGA BT C POpen"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPOpen(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPOpen(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPOpen(var P: TestPage "PGA BT C POpen"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPOpen(var P: TestPage "PGA BT C POpen"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPFind(var P: TestPage "PGA BT C PFind")
    begin
        AskPFind(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPFind(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPFind(P, 'c');
        end;
    end;

    local procedure AskPFind(var P: TestPage "PGA BT C PFind"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPFind(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPFind(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPFind(var P: TestPage "PGA BT C PFind"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPFind(var P: TestPage "PGA BT C PFind"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPFindF(var P: TestPage "PGA BT C PFindF")
    begin
        AskPFindF(P, 'a');
    end;

    local procedure AskPFindF(var P: TestPage "PGA BT C PFindF"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPFindF(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPFindF(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPFindF(var P: TestPage "PGA BT C PFindF"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPFindF(var P: TestPage "PGA BT C PFindF"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPNext(var P: TestPage "PGA BT C PNext")
    begin
        AskPNext(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPNext(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPNext(P, 'c');
        end;
    end;

    local procedure AskPNext(var P: TestPage "PGA BT C PNext"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPNext(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPNext(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPNext(var P: TestPage "PGA BT C PNext"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPNext(var P: TestPage "PGA BT C PNext"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPGet(var P: TestPage "PGA BT C PGet")
    begin
        AskPGet(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPGet(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPGet(P, 'c');
        end;
    end;

    local procedure AskPGet(var P: TestPage "PGA BT C PGet"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPGet(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPGet(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPGet(var P: TestPage "PGA BT C PGet"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPGet(var P: TestPage "PGA BT C PGet"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPCurr(var P: TestPage "PGA BT C PCurr")
    begin
        AskPCurr(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPCurr(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPCurr(P, 'c');
        end;
    end;

    local procedure AskPCurr(var P: TestPage "PGA BT C PCurr"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPCurr(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPCurr(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPCurr(var P: TestPage "PGA BT C PCurr"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPCurr(var P: TestPage "PGA BT C PCurr"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPNew(var P: TestPage "PGA BT C PNew")
    begin
        AskPNew(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPNew(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPNew(P, 'c');
        end;
    end;

    local procedure AskPNew(var P: TestPage "PGA BT C PNew"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPNew(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPNew(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPNew(var P: TestPage "PGA BT C PNew"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPNew(var P: TestPage "PGA BT C PNew"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPIns(var P: TestPage "PGA BT C PIns")
    begin
        AskPIns(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPIns(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPIns(P, 'c');
        end;
    end;

    local procedure AskPIns(var P: TestPage "PGA BT C PIns"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPIns(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPIns(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPIns(var P: TestPage "PGA BT C PIns"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPIns(var P: TestPage "PGA BT C PIns"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPMod(var P: TestPage "PGA BT C PMod")
    begin
        AskPMod(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPMod(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPMod(P, 'c');
        end;
    end;

    local procedure AskPMod(var P: TestPage "PGA BT C PMod"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPMod(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPMod(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPMod(var P: TestPage "PGA BT C PMod"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPMod(var P: TestPage "PGA BT C PMod"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPDel(var P: TestPage "PGA BT C PDel")
    begin
        AskPDel(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPDel(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPDel(P, 'c');
        end;
    end;

    local procedure AskPDel(var P: TestPage "PGA BT C PDel"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPDel(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPDel(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPDel(var P: TestPage "PGA BT C PDel"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPDel(var P: TestPage "PGA BT C PDel"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPClose(var P: TestPage "PGA BT C PClose")
    begin
        AskPClose(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskPClose(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskPClose(P, 'c');
        end;
    end;

    local procedure AskPClose(var P: TestPage "PGA BT C PClose"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKPClose(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAPClose(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKPClose(var P: TestPage "PGA BT C PClose"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPClose(var P: TestPage "PGA BT C PClose"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HTIns(var P: TestPage "PGA BT C TIns")
    begin
        AskTIns(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskTIns(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskTIns(P, 'c');
        end;
    end;

    local procedure AskTIns(var P: TestPage "PGA BT C TIns"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKTIns(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCATIns(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKTIns(var P: TestPage "PGA BT C TIns"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCATIns(var P: TestPage "PGA BT C TIns"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HTMod(var P: TestPage "PGA BT C TMod")
    begin
        AskTMod(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskTMod(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskTMod(P, 'c');
        end;
    end;

    local procedure AskTMod(var P: TestPage "PGA BT C TMod"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKTMod(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCATMod(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKTMod(var P: TestPage "PGA BT C TMod"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCATMod(var P: TestPage "PGA BT C TMod"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HTVal(var P: TestPage "PGA BT C TVal")
    begin
        AskTVal(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskTVal(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskTVal(P, 'c');
        end;
    end;

    local procedure AskTVal(var P: TestPage "PGA BT C TVal"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKTVal(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCATVal(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKTVal(var P: TestPage "PGA BT C TVal"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCATVal(var P: TestPage "PGA BT C TVal"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HXOpen(var P: TestPage "PGA BT C XOpen")
    begin
        AskXOpen(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskXOpen(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskXOpen(P, 'c');
        end;
    end;

    local procedure AskXOpen(var P: TestPage "PGA BT C XOpen"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKXOpen(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAXOpen(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKXOpen(var P: TestPage "PGA BT C XOpen"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAXOpen(var P: TestPage "PGA BT C XOpen"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HXGet(var P: TestPage "PGA BT C XGet")
    begin
        AskXGet(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskXGet(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskXGet(P, 'c');
        end;
    end;

    local procedure AskXGet(var P: TestPage "PGA BT C XGet"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKXGet(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAXGet(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKXGet(var P: TestPage "PGA BT C XGet"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAXGet(var P: TestPage "PGA BT C XGet"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HEPOpen(var P: TestPage "PGA BT C EPOpen")
    begin
        AskEPOpen(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskEPOpen(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskEPOpen(P, 'c');
        end;
    end;

    local procedure AskEPOpen(var P: TestPage "PGA BT C EPOpen"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKEPOpen(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAEPOpen(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKEPOpen(var P: TestPage "PGA BT C EPOpen"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAEPOpen(var P: TestPage "PGA BT C EPOpen"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HEPGet(var P: TestPage "PGA BT C EPGet")
    begin
        AskEPGet(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskEPGet(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskEPGet(P, 'c');
        end;
    end;

    local procedure AskEPGet(var P: TestPage "PGA BT C EPGet"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKEPGet(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAEPGet(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKEPGet(var P: TestPage "PGA BT C EPGet"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAEPGet(var P: TestPage "PGA BT C EPGet"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HETIns(var P: TestPage "PGA BT C ETIns")
    begin
        AskETIns(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskETIns(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskETIns(P, 'c');
        end;
    end;

    local procedure AskETIns(var P: TestPage "PGA BT C ETIns"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKETIns(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAETIns(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKETIns(var P: TestPage "PGA BT C ETIns"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAETIns(var P: TestPage "PGA BT C ETIns"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HETVal(var P: TestPage "PGA BT C ETVal")
    begin
        AskETVal(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskETVal(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskETVal(P, 'c');
        end;
    end;

    local procedure AskETVal(var P: TestPage "PGA BT C ETVal"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKETVal(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAETVal(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKETVal(var P: TestPage "PGA BT C ETVal"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAETVal(var P: TestPage "PGA BT C ETVal"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HNoIns(var P: TestPage "PGA BT C NoIns")
    begin
        AskNoIns(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskNoIns(P, 'b');
        end;
    end;

    local procedure AskNoIns(var P: TestPage "PGA BT C NoIns"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKNoIns(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCANoIns(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKNoIns(var P: TestPage "PGA BT C NoIns"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCANoIns(var P: TestPage "PGA BT C NoIns"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HNoMod(var P: TestPage "PGA BT C NoMod")
    begin
        AskNoMod(P, 'a');
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskNoMod(P, 'c');
        end;
    end;

    local procedure AskNoMod(var P: TestPage "PGA BT C NoMod"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKNoMod(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCANoMod(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKNoMod(var P: TestPage "PGA BT C NoMod"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCANoMod(var P: TestPage "PGA BT C NoMod"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HNoDel(var P: TestPage "PGA BT C NoDel")
    begin
        AskNoDel(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskNoDel(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskNoDel(P, 'c');
        end;
    end;

    local procedure AskNoDel(var P: TestPage "PGA BT C NoDel"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKNoDel(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCANoDel(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKNoDel(var P: TestPage "PGA BT C NoDel"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCANoDel(var P: TestPage "PGA BT C NoDel"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HView(var P: TestPage "PGA BT C View")
    begin
        AskView(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskView(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskView(P, 'c');
        end;
    end;

    local procedure AskView(var P: TestPage "PGA BT C View"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKView(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCAView(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKView(var P: TestPage "PGA BT C View"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAView(var P: TestPage "PGA BT C View"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HNoEdit(var P: TestPage "PGA BT C NoEdit")
    begin
        AskNoEdit(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskNoEdit(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskNoEdit(P, 'c');
        end;
    end;

    local procedure AskNoEdit(var P: TestPage "PGA BT C NoEdit"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKNoEdit(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCANoEdit(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKNoEdit(var P: TestPage "PGA BT C NoEdit"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCANoEdit(var P: TestPage "PGA BT C NoEdit"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HCurrNoEdit(var P: TestPage "PGA BT C CurrNoEdit")
    begin
        AskCurrNoEdit(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskCurrNoEdit(P, 'b');
        end;
        if P.Editable() then begin
            P.New();
            P."Code".SetValue('Z');
            P.Name.SetValue('y');
            P.First();
            AskCurrNoEdit(P, 'c');
        end;
    end;

    local procedure AskCurrNoEdit(var P: TestPage "PGA BT C CurrNoEdit"; Phase: Text)
    var
        E: Boolean;
    begin
        Out += Phase + ':';
        if TryOKCurrNoEdit(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ',';
        if TryCACurrNoEdit(P, E) then Out += Format(E, 0, 9) else Out += GetLastErrorCode();
        Out += ' ';
    end;

    [TryFunction]
    local procedure TryOKCurrNoEdit(var P: TestPage "PGA BT C CurrNoEdit"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCACurrNoEdit(var P: TestPage "PGA BT C CurrNoEdit"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;
}
