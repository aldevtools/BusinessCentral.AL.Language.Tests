// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Do triggers and event subscribers of a modal no-PageType page change what Enabled() of the built-in OK and Cancel answers?
// Every page has one thing (a page, table, field or page extension trigger, an event subscriber, or a property) that the
// page "Ctl" does not have. Every test runs one page six times: Page.RunModal with Rec (S), a Page variable without (V) and
// with LookupMode(true) (L), with two rows and with none. In the handler it asks Enabled() of OK and Cancel (a:), then
// after changing a row (b:) and after inserting one (c:) where the page is editable. "Triggers" lists what ran.
// The Ctl test is the control; a test that expects LikeControl() saw the same answers.
// local object: the page, table and subscriber shapes are what the test checks
// BC versions: 27, 28, 29

table 67032 "PGA BT N Row"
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

table 67033 "PGA BT N RowTIns"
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
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('TIns');
    end;
}

table 67034 "PGA BT N RowTMod"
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
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('TMod');
    end;
}

table 67035 "PGA BT N RowTVal"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30])
        {
    trigger OnValidate()
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('TVal');
    end;
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 67036 "PGA BT N RowETIns"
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

table 67037 "PGA BT N RowETVal"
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

page 67108 "PGA BT N Ctl"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67109 "PGA BT N POpen"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('POpen');
    end;
}

page 67110 "PGA BT N PFind"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PFind'); exit(Rec.Find(Which));
    end;
}

page 67111 "PGA BT N PFindF"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PFindF'); exit(false);
    end;
}

page 67112 "PGA BT N PNext"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PNext'); exit(Rec.Next(Steps));
    end;
}

page 67113 "PGA BT N PGet"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PGet');
    end;
}

page 67114 "PGA BT N PCurr"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PCurr');
    end;
}

page 67115 "PGA BT N PNew"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PNew');
    end;
}

page 67116 "PGA BT N PIns"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PIns'); exit(true);
    end;
}

page 67118 "PGA BT N PMod"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PMod'); exit(true);
    end;
}

page 67120 "PGA BT N PDel"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnDeleteRecord(): Boolean
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PDel'); exit(true);
    end;
}

page 67121 "PGA BT N PClose"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('PClose'); exit(true);
    end;
}

page 67122 "PGA BT N TIns"
{
    SourceTable = "PGA BT N RowTIns";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67123 "PGA BT N TMod"
{
    SourceTable = "PGA BT N RowTMod";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67124 "PGA BT N TVal"
{
    SourceTable = "PGA BT N RowTVal";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67125 "PGA BT N XOpen"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

pageextension 67010 "PGA BT N XOpen Ext" extends "PGA BT N XOpen"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('XOpen');
    end;
}

page 67126 "PGA BT N XGet"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

pageextension 67011 "PGA BT N XGet Ext" extends "PGA BT N XGet"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('XGet');
    end;
}

page 67127 "PGA BT N EPOpen"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67128 "PGA BT N EPGet"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67129 "PGA BT N ETIns"
{
    SourceTable = "PGA BT N RowETIns";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67131 "PGA BT N ETVal"
{
    SourceTable = "PGA BT N RowETVal";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67132 "PGA BT N NoIns"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67133 "PGA BT N NoMod"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    ModifyAllowed = false;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67134 "PGA BT N NoDel"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    DeleteAllowed = false;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67137 "PGA BT N View"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    SourceTableView = sorting("Code") order(descending);
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67138 "PGA BT N NoEdit"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    Editable = false;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

page 67139 "PGA BT N CurrNoEdit"
{
    SourceTable = "PGA BT N Row";
    ApplicationArea = All;
    layout { area(Content) { field("Code"; Rec."Code") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } } }
}

codeunit 67031 "PGA BT N Tests"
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N Ctl";
        Pg2: Page "PGA BT N Ctl";
        Pg4: Page "PGA BT N Ctl";
        Pg5: Page "PGA BT N Ctl";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartCtl(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N Ctl", Row);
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
        Act := Page.RunModal(Page::"PGA BT N Ctl", Row);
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

    local procedure StartCtl(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N POpen";
        Pg2: Page "PGA BT N POpen";
        Pg4: Page "PGA BT N POpen";
        Pg5: Page "PGA BT N POpen";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPOpen(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N POpen", Row);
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
        Act := Page.RunModal(Page::"PGA BT N POpen", Row);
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

    local procedure StartPOpen(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PFind";
        Pg2: Page "PGA BT N PFind";
        Pg4: Page "PGA BT N PFind";
        Pg5: Page "PGA BT N PFind";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPFind(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PFind", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PFind", Row);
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

    local procedure StartPFind(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PFindF";
        Pg2: Page "PGA BT N PFindF";
        Pg4: Page "PGA BT N PFindF";
        Pg5: Page "PGA BT N PFindF";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPFindF(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PFindF", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PFindF", Row);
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

    local procedure StartPFindF(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PNext";
        Pg2: Page "PGA BT N PNext";
        Pg4: Page "PGA BT N PNext";
        Pg5: Page "PGA BT N PNext";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPNext(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PNext", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PNext", Row);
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

    local procedure StartPNext(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PGet";
        Pg2: Page "PGA BT N PGet";
        Pg4: Page "PGA BT N PGet";
        Pg5: Page "PGA BT N PGet";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPGet(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PGet", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PGet", Row);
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

    local procedure StartPGet(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PCurr";
        Pg2: Page "PGA BT N PCurr";
        Pg4: Page "PGA BT N PCurr";
        Pg5: Page "PGA BT N PCurr";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPCurr(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PCurr", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PCurr", Row);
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

    local procedure StartPCurr(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PNew";
        Pg2: Page "PGA BT N PNew";
        Pg4: Page "PGA BT N PNew";
        Pg5: Page "PGA BT N PNew";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPNew(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PNew", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PNew", Row);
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

    local procedure StartPNew(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PIns";
        Pg2: Page "PGA BT N PIns";
        Pg4: Page "PGA BT N PIns";
        Pg5: Page "PGA BT N PIns";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPIns(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PIns", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PIns", Row);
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

    local procedure StartPIns(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PMod";
        Pg2: Page "PGA BT N PMod";
        Pg4: Page "PGA BT N PMod";
        Pg5: Page "PGA BT N PMod";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPMod(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PMod", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PMod", Row);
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

    local procedure StartPMod(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PDel";
        Pg2: Page "PGA BT N PDel";
        Pg4: Page "PGA BT N PDel";
        Pg5: Page "PGA BT N PDel";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPDel(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PDel", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PDel", Row);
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

    local procedure StartPDel(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N PClose";
        Pg2: Page "PGA BT N PClose";
        Pg4: Page "PGA BT N PClose";
        Pg5: Page "PGA BT N PClose";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartPClose(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N PClose", Row);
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
        Act := Page.RunModal(Page::"PGA BT N PClose", Row);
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

    local procedure StartPClose(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N RowTIns";
        Pg1: Page "PGA BT N TIns";
        Pg2: Page "PGA BT N TIns";
        Pg4: Page "PGA BT N TIns";
        Pg5: Page "PGA BT N TIns";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartTIns(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N TIns", Row);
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
        Act := Page.RunModal(Page::"PGA BT N TIns", Row);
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

    local procedure StartTIns(Rows: Integer; Name: Text; var Row: Record "PGA BT N RowTIns")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N RowTMod";
        Pg1: Page "PGA BT N TMod";
        Pg2: Page "PGA BT N TMod";
        Pg4: Page "PGA BT N TMod";
        Pg5: Page "PGA BT N TMod";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartTMod(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N TMod", Row);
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
        Act := Page.RunModal(Page::"PGA BT N TMod", Row);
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

    local procedure StartTMod(Rows: Integer; Name: Text; var Row: Record "PGA BT N RowTMod")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N RowTVal";
        Pg1: Page "PGA BT N TVal";
        Pg2: Page "PGA BT N TVal";
        Pg4: Page "PGA BT N TVal";
        Pg5: Page "PGA BT N TVal";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartTVal(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N TVal", Row);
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
        Act := Page.RunModal(Page::"PGA BT N TVal", Row);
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

    local procedure StartTVal(Rows: Integer; Name: Text; var Row: Record "PGA BT N RowTVal")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N XOpen";
        Pg2: Page "PGA BT N XOpen";
        Pg4: Page "PGA BT N XOpen";
        Pg5: Page "PGA BT N XOpen";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartXOpen(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N XOpen", Row);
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
        Act := Page.RunModal(Page::"PGA BT N XOpen", Row);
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

    local procedure StartXOpen(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N XGet";
        Pg2: Page "PGA BT N XGet";
        Pg4: Page "PGA BT N XGet";
        Pg5: Page "PGA BT N XGet";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartXGet(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N XGet", Row);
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
        Act := Page.RunModal(Page::"PGA BT N XGet", Row);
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

    local procedure StartXGet(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N EPOpen";
        Pg2: Page "PGA BT N EPOpen";
        Pg4: Page "PGA BT N EPOpen";
        Pg5: Page "PGA BT N EPOpen";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartEPOpen(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N EPOpen", Row);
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
        Act := Page.RunModal(Page::"PGA BT N EPOpen", Row);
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

    local procedure StartEPOpen(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N EPGet";
        Pg2: Page "PGA BT N EPGet";
        Pg4: Page "PGA BT N EPGet";
        Pg5: Page "PGA BT N EPGet";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartEPGet(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N EPGet", Row);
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
        Act := Page.RunModal(Page::"PGA BT N EPGet", Row);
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

    local procedure StartEPGet(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N RowETIns";
        Pg1: Page "PGA BT N ETIns";
        Pg2: Page "PGA BT N ETIns";
        Pg4: Page "PGA BT N ETIns";
        Pg5: Page "PGA BT N ETIns";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartETIns(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N ETIns", Row);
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
        Act := Page.RunModal(Page::"PGA BT N ETIns", Row);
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

    local procedure StartETIns(Rows: Integer; Name: Text; var Row: Record "PGA BT N RowETIns")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N RowETVal";
        Pg1: Page "PGA BT N ETVal";
        Pg2: Page "PGA BT N ETVal";
        Pg4: Page "PGA BT N ETVal";
        Pg5: Page "PGA BT N ETVal";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartETVal(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N ETVal", Row);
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
        Act := Page.RunModal(Page::"PGA BT N ETVal", Row);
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

    local procedure StartETVal(Rows: Integer; Name: Text; var Row: Record "PGA BT N RowETVal")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N NoIns";
        Pg2: Page "PGA BT N NoIns";
        Pg4: Page "PGA BT N NoIns";
        Pg5: Page "PGA BT N NoIns";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartNoIns(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N NoIns", Row);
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
        Act := Page.RunModal(Page::"PGA BT N NoIns", Row);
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

    local procedure StartNoIns(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N NoMod";
        Pg2: Page "PGA BT N NoMod";
        Pg4: Page "PGA BT N NoMod";
        Pg5: Page "PGA BT N NoMod";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartNoMod(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N NoMod", Row);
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
        Act := Page.RunModal(Page::"PGA BT N NoMod", Row);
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

    local procedure StartNoMod(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N NoDel";
        Pg2: Page "PGA BT N NoDel";
        Pg4: Page "PGA BT N NoDel";
        Pg5: Page "PGA BT N NoDel";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartNoDel(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N NoDel", Row);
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
        Act := Page.RunModal(Page::"PGA BT N NoDel", Row);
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

    local procedure StartNoDel(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N View";
        Pg2: Page "PGA BT N View";
        Pg4: Page "PGA BT N View";
        Pg5: Page "PGA BT N View";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartView(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N View", Row);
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
        Act := Page.RunModal(Page::"PGA BT N View", Row);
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

    local procedure StartView(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N NoEdit";
        Pg2: Page "PGA BT N NoEdit";
        Pg4: Page "PGA BT N NoEdit";
        Pg5: Page "PGA BT N NoEdit";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartNoEdit(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N NoEdit", Row);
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
        Act := Page.RunModal(Page::"PGA BT N NoEdit", Row);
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

    local procedure StartNoEdit(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
        Row: Record "PGA BT N Row";
        Pg1: Page "PGA BT N CurrNoEdit";
        Pg2: Page "PGA BT N CurrNoEdit";
        Pg4: Page "PGA BT N CurrNoEdit";
        Pg5: Page "PGA BT N CurrNoEdit";
        Log: Codeunit "PGA BT N Log";
        Act: Action;
    begin
        Out := '';
        Trg := '';
        StartCurrNoEdit(2, 'S2', Row);
        Act := Page.RunModal(Page::"PGA BT N CurrNoEdit", Row);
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
        Act := Page.RunModal(Page::"PGA BT N CurrNoEdit", Row);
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

    local procedure StartCurrNoEdit(Rows: Integer; Name: Text; var Row: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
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
    procedure HCtl(var P: TestPage "PGA BT N Ctl")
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

    local procedure AskCtl(var P: TestPage "PGA BT N Ctl"; Phase: Text)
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
    local procedure TryOKCtl(var P: TestPage "PGA BT N Ctl"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCACtl(var P: TestPage "PGA BT N Ctl"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPOpen(var P: TestPage "PGA BT N POpen")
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

    local procedure AskPOpen(var P: TestPage "PGA BT N POpen"; Phase: Text)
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
    local procedure TryOKPOpen(var P: TestPage "PGA BT N POpen"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPOpen(var P: TestPage "PGA BT N POpen"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPFind(var P: TestPage "PGA BT N PFind")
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

    local procedure AskPFind(var P: TestPage "PGA BT N PFind"; Phase: Text)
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
    local procedure TryOKPFind(var P: TestPage "PGA BT N PFind"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPFind(var P: TestPage "PGA BT N PFind"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPFindF(var P: TestPage "PGA BT N PFindF")
    begin
        AskPFindF(P, 'a');
    end;

    local procedure AskPFindF(var P: TestPage "PGA BT N PFindF"; Phase: Text)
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
    local procedure TryOKPFindF(var P: TestPage "PGA BT N PFindF"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPFindF(var P: TestPage "PGA BT N PFindF"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPNext(var P: TestPage "PGA BT N PNext")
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

    local procedure AskPNext(var P: TestPage "PGA BT N PNext"; Phase: Text)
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
    local procedure TryOKPNext(var P: TestPage "PGA BT N PNext"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPNext(var P: TestPage "PGA BT N PNext"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPGet(var P: TestPage "PGA BT N PGet")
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

    local procedure AskPGet(var P: TestPage "PGA BT N PGet"; Phase: Text)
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
    local procedure TryOKPGet(var P: TestPage "PGA BT N PGet"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPGet(var P: TestPage "PGA BT N PGet"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPCurr(var P: TestPage "PGA BT N PCurr")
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

    local procedure AskPCurr(var P: TestPage "PGA BT N PCurr"; Phase: Text)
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
    local procedure TryOKPCurr(var P: TestPage "PGA BT N PCurr"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPCurr(var P: TestPage "PGA BT N PCurr"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPNew(var P: TestPage "PGA BT N PNew")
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

    local procedure AskPNew(var P: TestPage "PGA BT N PNew"; Phase: Text)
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
    local procedure TryOKPNew(var P: TestPage "PGA BT N PNew"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPNew(var P: TestPage "PGA BT N PNew"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPIns(var P: TestPage "PGA BT N PIns")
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

    local procedure AskPIns(var P: TestPage "PGA BT N PIns"; Phase: Text)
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
    local procedure TryOKPIns(var P: TestPage "PGA BT N PIns"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPIns(var P: TestPage "PGA BT N PIns"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPMod(var P: TestPage "PGA BT N PMod")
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

    local procedure AskPMod(var P: TestPage "PGA BT N PMod"; Phase: Text)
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
    local procedure TryOKPMod(var P: TestPage "PGA BT N PMod"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPMod(var P: TestPage "PGA BT N PMod"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPDel(var P: TestPage "PGA BT N PDel")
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

    local procedure AskPDel(var P: TestPage "PGA BT N PDel"; Phase: Text)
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
    local procedure TryOKPDel(var P: TestPage "PGA BT N PDel"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPDel(var P: TestPage "PGA BT N PDel"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HPClose(var P: TestPage "PGA BT N PClose")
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

    local procedure AskPClose(var P: TestPage "PGA BT N PClose"; Phase: Text)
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
    local procedure TryOKPClose(var P: TestPage "PGA BT N PClose"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAPClose(var P: TestPage "PGA BT N PClose"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HTIns(var P: TestPage "PGA BT N TIns")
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

    local procedure AskTIns(var P: TestPage "PGA BT N TIns"; Phase: Text)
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
    local procedure TryOKTIns(var P: TestPage "PGA BT N TIns"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCATIns(var P: TestPage "PGA BT N TIns"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HTMod(var P: TestPage "PGA BT N TMod")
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

    local procedure AskTMod(var P: TestPage "PGA BT N TMod"; Phase: Text)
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
    local procedure TryOKTMod(var P: TestPage "PGA BT N TMod"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCATMod(var P: TestPage "PGA BT N TMod"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HTVal(var P: TestPage "PGA BT N TVal")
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

    local procedure AskTVal(var P: TestPage "PGA BT N TVal"; Phase: Text)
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
    local procedure TryOKTVal(var P: TestPage "PGA BT N TVal"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCATVal(var P: TestPage "PGA BT N TVal"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HXOpen(var P: TestPage "PGA BT N XOpen")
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

    local procedure AskXOpen(var P: TestPage "PGA BT N XOpen"; Phase: Text)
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
    local procedure TryOKXOpen(var P: TestPage "PGA BT N XOpen"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAXOpen(var P: TestPage "PGA BT N XOpen"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HXGet(var P: TestPage "PGA BT N XGet")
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

    local procedure AskXGet(var P: TestPage "PGA BT N XGet"; Phase: Text)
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
    local procedure TryOKXGet(var P: TestPage "PGA BT N XGet"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAXGet(var P: TestPage "PGA BT N XGet"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HEPOpen(var P: TestPage "PGA BT N EPOpen")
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

    local procedure AskEPOpen(var P: TestPage "PGA BT N EPOpen"; Phase: Text)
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
    local procedure TryOKEPOpen(var P: TestPage "PGA BT N EPOpen"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAEPOpen(var P: TestPage "PGA BT N EPOpen"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HEPGet(var P: TestPage "PGA BT N EPGet")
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

    local procedure AskEPGet(var P: TestPage "PGA BT N EPGet"; Phase: Text)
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
    local procedure TryOKEPGet(var P: TestPage "PGA BT N EPGet"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAEPGet(var P: TestPage "PGA BT N EPGet"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HETIns(var P: TestPage "PGA BT N ETIns")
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

    local procedure AskETIns(var P: TestPage "PGA BT N ETIns"; Phase: Text)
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
    local procedure TryOKETIns(var P: TestPage "PGA BT N ETIns"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAETIns(var P: TestPage "PGA BT N ETIns"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HETVal(var P: TestPage "PGA BT N ETVal")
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

    local procedure AskETVal(var P: TestPage "PGA BT N ETVal"; Phase: Text)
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
    local procedure TryOKETVal(var P: TestPage "PGA BT N ETVal"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAETVal(var P: TestPage "PGA BT N ETVal"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HNoIns(var P: TestPage "PGA BT N NoIns")
    begin
        AskNoIns(P, 'a');
        if P.Editable() and (RowsN > 0) then begin
            P.Name.SetValue('x');
            P.Next();
            AskNoIns(P, 'b');
        end;
    end;

    local procedure AskNoIns(var P: TestPage "PGA BT N NoIns"; Phase: Text)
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
    local procedure TryOKNoIns(var P: TestPage "PGA BT N NoIns"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCANoIns(var P: TestPage "PGA BT N NoIns"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HNoMod(var P: TestPage "PGA BT N NoMod")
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

    local procedure AskNoMod(var P: TestPage "PGA BT N NoMod"; Phase: Text)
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
    local procedure TryOKNoMod(var P: TestPage "PGA BT N NoMod"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCANoMod(var P: TestPage "PGA BT N NoMod"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HNoDel(var P: TestPage "PGA BT N NoDel")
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

    local procedure AskNoDel(var P: TestPage "PGA BT N NoDel"; Phase: Text)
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
    local procedure TryOKNoDel(var P: TestPage "PGA BT N NoDel"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCANoDel(var P: TestPage "PGA BT N NoDel"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HView(var P: TestPage "PGA BT N View")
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

    local procedure AskView(var P: TestPage "PGA BT N View"; Phase: Text)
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
    local procedure TryOKView(var P: TestPage "PGA BT N View"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCAView(var P: TestPage "PGA BT N View"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HNoEdit(var P: TestPage "PGA BT N NoEdit")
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

    local procedure AskNoEdit(var P: TestPage "PGA BT N NoEdit"; Phase: Text)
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
    local procedure TryOKNoEdit(var P: TestPage "PGA BT N NoEdit"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCANoEdit(var P: TestPage "PGA BT N NoEdit"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;

    [ModalPageHandler]
    procedure HCurrNoEdit(var P: TestPage "PGA BT N CurrNoEdit")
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

    local procedure AskCurrNoEdit(var P: TestPage "PGA BT N CurrNoEdit"; Phase: Text)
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
    local procedure TryOKCurrNoEdit(var P: TestPage "PGA BT N CurrNoEdit"; var E: Boolean)
    begin
        E := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCACurrNoEdit(var P: TestPage "PGA BT N CurrNoEdit"; var E: Boolean)
    begin
        E := P.Cancel().Enabled();
    end;
}
