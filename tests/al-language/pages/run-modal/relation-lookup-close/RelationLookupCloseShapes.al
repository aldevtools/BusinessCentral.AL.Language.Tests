// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage lookup of a TableRelation field, ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Assert.
// Probe (values observed on BC 28.5 on 2026-12-26; not observed on BC 27 or 29). Area: whether a lookup from a TableRelation
//   field of a Card writes the row the lookup page stands on, over the lookup page's shape and the way the handler leaves it.
// Cells: lookup page Pl (List), Act (List with an action calling CurrPage.Close()), FB (List with a FactBox), Card, Sub (List
//   with an OnQueryClosePageEvent subscriber). Handler: ret (returns, invokes nothing), go_ret (moves to the second row, then
//   returns), go_ok, go_cancel, go_close (TestPage.Close()), go_action and action (the page's own close action).
// local object: the lookup page shapes are what the tests check
// BC versions: 27, 28, 29

table 96201 "RLC Pl" { LookupPageId = "RLC Pl Page"; fields { field(1; Code; Code[10]) { } } keys { key(PK; Code) { } } }
table 96202 "RLC Act" { LookupPageId = "RLC Act Page"; fields { field(1; Code; Code[10]) { } } keys { key(PK; Code) { } } }
table 96203 "RLC FB" { LookupPageId = "RLC FB Page"; fields { field(1; Code; Code[10]) { } } keys { key(PK; Code) { } } }
table 96204 "RLC Card" { LookupPageId = "RLC Card Page"; fields { field(1; Code; Code[10]) { } } keys { key(PK; Code) { } } }
table 96205 "RLC Sub" { LookupPageId = "RLC Sub Page"; fields { field(1; Code; Code[10]) { } } keys { key(PK; Code) { } } }
table 96207 "RLC Row" { fields { field(1; No; Code[10]) { } field(2; RefPl; Code[10]) { TableRelation = "RLC Pl"; } field(3; RefAct; Code[10]) { TableRelation = "RLC Act"; } field(4; RefFB; Code[10]) { TableRelation = "RLC FB"; } field(5; RefCard; Code[10]) { TableRelation = "RLC Card"; } field(6; RefSub; Code[10]) { TableRelation = "RLC Sub"; } } keys { key(PK; No) { } } }
codeunit 96200 "RLC Cfg"
{
    SingleInstance = true;
    var M: Integer; L: Text;
    procedure Set(NewM: Integer) begin M := NewM; L := ''; end;
    procedure Mode(): Integer begin exit(M); end;
    procedure Log(T: Text) begin L += T + ';'; end;
    procedure Take(): Text var T: Text; begin T := L; L := ''; exit(T); end;
    [EventSubscriber(ObjectType::Page, Page::"RLC Sub Page", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QSub(var Rec: Record "RLC Sub"; var AllowClose: Boolean) begin L += 'evQ ' + Rec.Code + ';'; end;
}
page 96206 "RLC Info" { PageType = CardPart; SourceTable = "RLC FB"; layout { area(Content) { field(Code; Rec.Code) { ApplicationArea = All; } } } }
page 96200 "RLC Pl Page"
{
    PageType = List; SourceTable = "RLC Pl"; ApplicationArea = All; UsageCategory = None; Editable = false;
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { } } } }
    
    var Cfg: Codeunit "RLC Cfg";
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Cfg.Log('Q ' + Format(CloseAction) + ' ' + Rec.Code); exit(true); end;
    trigger OnClosePage() begin Cfg.Log('C'); end;
}
page 96201 "RLC Act Page"
{
    PageType = List; SourceTable = "RLC Act"; ApplicationArea = All; UsageCategory = None; Editable = false;
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { } } } }
    actions { area(Processing) { action(CloseMe) { ApplicationArea = All; trigger OnAction() begin CurrPage.Close(); end; } } }
    var Cfg: Codeunit "RLC Cfg";
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Cfg.Log('Q ' + Format(CloseAction) + ' ' + Rec.Code); exit(true); end;
    trigger OnClosePage() begin Cfg.Log('C'); end;
}
page 96203 "RLC FB Page"
{
    PageType = List; SourceTable = "RLC FB"; ApplicationArea = All; UsageCategory = None; Editable = false;
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { } } } area(FactBoxes) { part(Info; "RLC Info") { ApplicationArea = All; SubPageLink = Code = field(Code); } } }
    
    var Cfg: Codeunit "RLC Cfg";
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Cfg.Log('Q ' + Format(CloseAction) + ' ' + Rec.Code); exit(true); end;
    trigger OnClosePage() begin Cfg.Log('C'); end;
}
page 96204 "RLC Card Page"
{
    PageType = Card; SourceTable = "RLC Card"; ApplicationArea = All; UsageCategory = None; Editable = false;
    layout { area(Content) { field(Code; Rec.Code) { } } }
    
    var Cfg: Codeunit "RLC Cfg";
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Cfg.Log('Q ' + Format(CloseAction) + ' ' + Rec.Code); exit(true); end;
    trigger OnClosePage() begin Cfg.Log('C'); end;
}
page 96205 "RLC Sub Page"
{
    PageType = List; SourceTable = "RLC Sub"; ApplicationArea = All; UsageCategory = None; Editable = false;
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { } } } }
    
    var Cfg: Codeunit "RLC Cfg";
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Cfg.Log('Q ' + Format(CloseAction) + ' ' + Rec.Code); exit(true); end;
    trigger OnClosePage() begin Cfg.Log('C'); end;
}
page 96207 "RLC Origin"
{
    PageType = Card; SourceTable = "RLC Row"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field(No; Rec.No) { } field(RefPl; Rec.RefPl) { } field(RefAct; Rec.RefAct) { } field(RefFB; Rec.RefFB) { } field(RefCard; Rec.RefCard) { } field(RefSub; Rec.RefSub) { } } }
    actions { area(Processing) { action(ShowPl) { ApplicationArea = All; trigger OnAction() begin Cfg.Log('rec=' + Rec.RefPl + ' xrec=' + xRec.RefPl); end; } action(ShowAct) { ApplicationArea = All; trigger OnAction() begin Cfg.Log('rec=' + Rec.RefAct + ' xrec=' + xRec.RefAct); end; } action(ShowFB) { ApplicationArea = All; trigger OnAction() begin Cfg.Log('rec=' + Rec.RefFB + ' xrec=' + xRec.RefFB); end; } action(ShowCard) { ApplicationArea = All; trigger OnAction() begin Cfg.Log('rec=' + Rec.RefCard + ' xrec=' + xRec.RefCard); end; } action(ShowSub) { ApplicationArea = All; trigger OnAction() begin Cfg.Log('rec=' + Rec.RefSub + ' xrec=' + xRec.RefSub); end; } } }
    var Cfg: Codeunit "RLC Cfg";
}
codeunit 96201 "RLC Tests"
{
    Subtype = Test;
    var
        Cfg: Codeunit "RLC Cfg";
        Assert: Codeunit Assert;
    local procedure Setup(M: Integer)
    var TPl: Record "RLC Pl"; TAct: Record "RLC Act"; TFB: Record "RLC FB"; TCard: Record "RLC Card"; TSub: Record "RLC Sub"; R: Record "RLC Row";
    begin
        TPl.DeleteAll(); TPl.Code := 'C1'; TPl.Insert(); TPl.Code := 'C2'; TPl.Insert(); TAct.DeleteAll(); TAct.Code := 'C1'; TAct.Insert(); TAct.Code := 'C2'; TAct.Insert(); TFB.DeleteAll(); TFB.Code := 'C1'; TFB.Insert(); TFB.Code := 'C2'; TFB.Insert(); TCard.DeleteAll(); TCard.Code := 'C1'; TCard.Insert(); TCard.Code := 'C2'; TCard.Insert(); TSub.DeleteAll(); TSub.Code := 'C1'; TSub.Insert(); TSub.Code := 'C2'; TSub.Insert(); R.DeleteAll(); R.No := 'R1'; R.Insert();
        Commit();
        Cfg.Set(M);
    end;
    [Test]
    [HandlerFunctions('PlModal')]
    procedure Pl_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(0);
        Origin.OpenEdit();
        Origin.RefPl.Lookup();
        Value := Origin.RefPl.Value();
        CloseLog := Cfg.Take();
        Origin.ShowPl.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C1', Value, 'field value');
        Assert.AreEqual('C1', Row.RefPl, 'stored value');
        Assert.AreEqual('Q LookupCancel C1;C;rec=C1 xrec=C1;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('PlModal')]
    procedure Pl_go_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(1);
        Origin.OpenEdit();
        Origin.RefPl.Lookup();
        Value := Origin.RefPl.Value();
        CloseLog := Cfg.Take();
        Origin.ShowPl.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefPl, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('PlModal')]
    procedure Pl_go_ok()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(2);
        Origin.OpenEdit();
        Origin.RefPl.Lookup();
        Value := Origin.RefPl.Value();
        CloseLog := Cfg.Take();
        Origin.ShowPl.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefPl, 'stored value');
        Assert.AreEqual('Q LookupOK C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('PlModal')]
    procedure Pl_go_cancel()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(3);
        Origin.OpenEdit();
        Origin.RefPl.Lookup();
        Value := Origin.RefPl.Value();
        CloseLog := Cfg.Take();
        Origin.ShowPl.Invoke();
        Row.Get('R1');
        Assert.AreEqual('', Value, 'field value');
        Assert.AreEqual('', Row.RefPl, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec= xrec=;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('PlModal')]
    procedure Pl_go_close()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(4);
        Origin.OpenEdit();
        Origin.RefPl.Lookup();
        Value := Origin.RefPl.Value();
        CloseLog := Cfg.Take();
        Origin.ShowPl.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefPl, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('ActModal')]
    procedure Act_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(0);
        Origin.OpenEdit();
        Origin.RefAct.Lookup();
        Value := Origin.RefAct.Value();
        CloseLog := Cfg.Take();
        Origin.ShowAct.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C1', Value, 'field value');
        Assert.AreEqual('C1', Row.RefAct, 'stored value');
        Assert.AreEqual('Q LookupCancel C1;C;rec=C1 xrec=C1;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('ActModal')]
    procedure Act_go_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(1);
        Origin.OpenEdit();
        Origin.RefAct.Lookup();
        Value := Origin.RefAct.Value();
        CloseLog := Cfg.Take();
        Origin.ShowAct.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefAct, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('ActModal')]
    procedure Act_go_ok()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(2);
        Origin.OpenEdit();
        Origin.RefAct.Lookup();
        Value := Origin.RefAct.Value();
        CloseLog := Cfg.Take();
        Origin.ShowAct.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefAct, 'stored value');
        Assert.AreEqual('Q LookupOK C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('ActModal')]
    procedure Act_go_cancel()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(3);
        Origin.OpenEdit();
        Origin.RefAct.Lookup();
        Value := Origin.RefAct.Value();
        CloseLog := Cfg.Take();
        Origin.ShowAct.Invoke();
        Row.Get('R1');
        Assert.AreEqual('', Value, 'field value');
        Assert.AreEqual('', Row.RefAct, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec= xrec=;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('ActModal')]
    procedure Act_go_close()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(4);
        Origin.OpenEdit();
        Origin.RefAct.Lookup();
        Value := Origin.RefAct.Value();
        CloseLog := Cfg.Take();
        Origin.ShowAct.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefAct, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('ActModal')]
    procedure Act_go_action()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(5);
        Origin.OpenEdit();
        Origin.RefAct.Lookup();
        Value := Origin.RefAct.Value();
        CloseLog := Cfg.Take();
        Origin.ShowAct.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefAct, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('ActModal')]
    procedure Act_action()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(6);
        Origin.OpenEdit();
        Origin.RefAct.Lookup();
        Value := Origin.RefAct.Value();
        CloseLog := Cfg.Take();
        Origin.ShowAct.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C1', Value, 'field value');
        Assert.AreEqual('C1', Row.RefAct, 'stored value');
        Assert.AreEqual('Q LookupCancel C1;C;rec=C1 xrec=C1;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('FBModal')]
    procedure FB_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(0);
        Origin.OpenEdit();
        Origin.RefFB.Lookup();
        Value := Origin.RefFB.Value();
        CloseLog := Cfg.Take();
        Origin.ShowFB.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C1', Value, 'field value');
        Assert.AreEqual('C1', Row.RefFB, 'stored value');
        Assert.AreEqual('Q LookupCancel C1;C;rec=C1 xrec=C1;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('FBModal')]
    procedure FB_go_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(1);
        Origin.OpenEdit();
        Origin.RefFB.Lookup();
        Value := Origin.RefFB.Value();
        CloseLog := Cfg.Take();
        Origin.ShowFB.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefFB, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('FBModal')]
    procedure FB_go_ok()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(2);
        Origin.OpenEdit();
        Origin.RefFB.Lookup();
        Value := Origin.RefFB.Value();
        CloseLog := Cfg.Take();
        Origin.ShowFB.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefFB, 'stored value');
        Assert.AreEqual('Q LookupOK C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('FBModal')]
    procedure FB_go_cancel()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(3);
        Origin.OpenEdit();
        Origin.RefFB.Lookup();
        Value := Origin.RefFB.Value();
        CloseLog := Cfg.Take();
        Origin.ShowFB.Invoke();
        Row.Get('R1');
        Assert.AreEqual('', Value, 'field value');
        Assert.AreEqual('', Row.RefFB, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec= xrec=;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('FBModal')]
    procedure FB_go_close()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(4);
        Origin.OpenEdit();
        Origin.RefFB.Lookup();
        Value := Origin.RefFB.Value();
        CloseLog := Cfg.Take();
        Origin.ShowFB.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefFB, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('CardModal')]
    procedure Card_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(0);
        Origin.OpenEdit();
        Origin.RefCard.Lookup();
        Value := Origin.RefCard.Value();
        CloseLog := Cfg.Take();
        Origin.ShowCard.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C1', Value, 'field value');
        Assert.AreEqual('C1', Row.RefCard, 'stored value');
        Assert.AreEqual('Q LookupCancel C1;C;rec=C1 xrec=C1;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('CardModal')]
    procedure Card_go_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(1);
        Origin.OpenEdit();
        Origin.RefCard.Lookup();
        Value := Origin.RefCard.Value();
        CloseLog := Cfg.Take();
        Origin.ShowCard.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefCard, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('CardModal')]
    procedure Card_go_ok()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(2);
        Origin.OpenEdit();
        Origin.RefCard.Lookup();
        Value := Origin.RefCard.Value();
        CloseLog := Cfg.Take();
        Origin.ShowCard.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefCard, 'stored value');
        Assert.AreEqual('Q LookupOK C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('CardModal')]
    procedure Card_go_cancel()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(3);
        Origin.OpenEdit();
        Origin.RefCard.Lookup();
        Value := Origin.RefCard.Value();
        CloseLog := Cfg.Take();
        Origin.ShowCard.Invoke();
        Row.Get('R1');
        Assert.AreEqual('', Value, 'field value');
        Assert.AreEqual('', Row.RefCard, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec= xrec=;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('CardModal')]
    procedure Card_go_close()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(4);
        Origin.OpenEdit();
        Origin.RefCard.Lookup();
        Value := Origin.RefCard.Value();
        CloseLog := Cfg.Take();
        Origin.ShowCard.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefCard, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('SubModal')]
    procedure Sub_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(0);
        Origin.OpenEdit();
        Origin.RefSub.Lookup();
        Value := Origin.RefSub.Value();
        CloseLog := Cfg.Take();
        Origin.ShowSub.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C1', Value, 'field value');
        Assert.AreEqual('C1', Row.RefSub, 'stored value');
        Assert.AreEqual('Q LookupCancel C1;evQ C1;C;rec=C1 xrec=C1;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('SubModal')]
    procedure Sub_go_ret()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(1);
        Origin.OpenEdit();
        Origin.RefSub.Lookup();
        Value := Origin.RefSub.Value();
        CloseLog := Cfg.Take();
        Origin.ShowSub.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefSub, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;evQ C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('SubModal')]
    procedure Sub_go_ok()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(2);
        Origin.OpenEdit();
        Origin.RefSub.Lookup();
        Value := Origin.RefSub.Value();
        CloseLog := Cfg.Take();
        Origin.ShowSub.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefSub, 'stored value');
        Assert.AreEqual('Q LookupOK C2;evQ C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('SubModal')]
    procedure Sub_go_cancel()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(3);
        Origin.OpenEdit();
        Origin.RefSub.Lookup();
        Value := Origin.RefSub.Value();
        CloseLog := Cfg.Take();
        Origin.ShowSub.Invoke();
        Row.Get('R1');
        Assert.AreEqual('', Value, 'field value');
        Assert.AreEqual('', Row.RefSub, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;evQ C2;C;rec= xrec=;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [Test]
    [HandlerFunctions('SubModal')]
    procedure Sub_go_close()
    var
        Origin: TestPage "RLC Origin";
        Row: Record "RLC Row";
        Value: Text;
        CloseLog: Text;
    begin
        Setup(4);
        Origin.OpenEdit();
        Origin.RefSub.Lookup();
        Value := Origin.RefSub.Value();
        CloseLog := Cfg.Take();
        Origin.ShowSub.Invoke();
        Row.Get('R1');
        Assert.AreEqual('C2', Value, 'field value');
        Assert.AreEqual('C2', Row.RefSub, 'stored value');
        Assert.AreEqual('Q LookupCancel C2;evQ C2;C;rec=C2 xrec=C2;', CloseLog + Cfg.Take(), 'lookup page close, then Rec and xRec of the origin page');
    end;
    [ModalPageHandler] procedure PlModal(var P: TestPage "RLC Pl Page")
    begin
        case Cfg.Mode() of
            1: P.GoToKey('C2');
            2: begin P.GoToKey('C2'); P.OK().Invoke(); end;
            3: begin P.GoToKey('C2'); P.Cancel().Invoke(); end;
            4: begin P.GoToKey('C2'); P.Close(); end;
        end;
    end;
    [ModalPageHandler] procedure ActModal(var P: TestPage "RLC Act Page")
    begin
        case Cfg.Mode() of
            1: P.GoToKey('C2');
            2: begin P.GoToKey('C2'); P.OK().Invoke(); end;
            3: begin P.GoToKey('C2'); P.Cancel().Invoke(); end;
            4: begin P.GoToKey('C2'); P.Close(); end; 5: begin P.GoToKey('C2'); P.CloseMe.Invoke(); end; 6: P.CloseMe.Invoke();
        end;
    end;
    [ModalPageHandler] procedure FBModal(var P: TestPage "RLC FB Page")
    begin
        case Cfg.Mode() of
            1: P.GoToKey('C2');
            2: begin P.GoToKey('C2'); P.OK().Invoke(); end;
            3: begin P.GoToKey('C2'); P.Cancel().Invoke(); end;
            4: begin P.GoToKey('C2'); P.Close(); end;
        end;
    end;
    [ModalPageHandler] procedure CardModal(var P: TestPage "RLC Card Page")
    begin
        case Cfg.Mode() of
            1: P.GoToKey('C2');
            2: begin P.GoToKey('C2'); P.OK().Invoke(); end;
            3: begin P.GoToKey('C2'); P.Cancel().Invoke(); end;
            4: begin P.GoToKey('C2'); P.Close(); end;
        end;
    end;
    [ModalPageHandler] procedure SubModal(var P: TestPage "RLC Sub Page")
    begin
        case Cfg.Mode() of
            1: P.GoToKey('C2');
            2: begin P.GoToKey('C2'); P.OK().Invoke(); end;
            3: begin P.GoToKey('C2'); P.Cancel().Invoke(); end;
            4: begin P.GoToKey('C2'); P.Close(); end;
        end;
    end;
}
