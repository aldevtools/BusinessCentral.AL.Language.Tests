// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-event-types
// Scope: in-scope (Cloud)
// Fixtures used: codeunit Assert
// local object: the pages under test (their triggers and the actions that open them are what the cells measure) and the subscribers to their events.
// Probe (al-runner 6924): an action deletes the row of a page that has subscribers to OnQueryClosePageEvent and
//   OnClosePageEvent. The page is opened in 48 ways (TestPage, Page.Run, Page.RunModal, Page variables, handlers,
//   RunObject actions of a card and a list, lookup and drill-down). Each test logs the triggers, the events, the TestPage
//   after the delete and the next close. A test is named <way>_<rows>_<subscriber>: one or two rows; the subscriber
//   allows the close, answers AllowClose := false, or raises in one of the two events.
//   The values were read on 28.5. The FlowFieldDrillDown cells never open the page: the drill-down itself raises.
// BC versions: 27-29

table 94307 "EVT GoneOpen Row"
{
    LookupPageId = "EVT GoneOpen Card";
    fields { field(1; Id; Integer) { } field(2; Num; Integer) { } }
    keys { key(PK; Id) { } }
}

table 94308 "EVT GoneOpen PRow"
{
    
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
}

page 94302 "EVT GoneOpen Part"
{
    PageType = ListPart;
    SourceTable = "EVT GoneOpen PRow";
    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('P.query ' + Format(CloseAction)); exit(true); end;
    trigger OnClosePage() begin T.Add('P.close'); end;
    var T: Codeunit "EVT GoneOpen Trace";
}

page 94300 "EVT GoneOpen Card"
{
    PageType = Card;
    SourceTable = "EVT GoneOpen Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; }
         } }
    actions { area(Processing) { action(Del) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('T.query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('T.close ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Add('agr ' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin T.Add('agcr ' + Format(Rec.Id)); end;
    procedure Hand(X: Integer) begin H := X; end;
    var T: Codeunit "EVT GoneOpen Trace"; H: Integer;
}

page 94301 "EVT GoneOpen PCard"
{
    PageType = Card;
    SourceTable = "EVT GoneOpen Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; }
        part(Lines; "EVT GoneOpen Part") { ApplicationArea = All; } } }
    actions { area(Processing) { action(Del) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('T.query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('T.close ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Add('agr ' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin T.Add('agcr ' + Format(Rec.Id)); end;
    procedure Hand(X: Integer) begin H := X; end;
    var T: Codeunit "EVT GoneOpen Trace"; H: Integer;
}

table 94309 "EVT GoneOpen Rel"
{
    fields { field(1; Id; Integer) { } field(2; Ref; Integer) { TableRelation = "EVT GoneOpen Row"; } field(3; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("EVT GoneOpen Row"); } }
    keys { key(PK; Id) { } }
}

page 94305 "EVT GoneOpen RelCard"
{
    PageType = Card; SourceTable = "EVT GoneOpen Rel";
    layout { area(Content) {
        field(Ref; Rec.Ref) { ApplicationArea = All; }
        field(Cnt; Rec.Cnt) { ApplicationArea = All; }
        field(Look; Txt) { ApplicationArea = All; trigger OnLookup(var Text: Text): Boolean var R: Record "EVT GoneOpen Row"; begin R.Get(1); Page.RunModal(Page::"EVT GoneOpen Card", R); end; }
        field(Dril; Txt) { ApplicationArea = All; trigger OnDrillDown() var R: Record "EVT GoneOpen Row"; begin R.Get(1); Page.Run(Page::"EVT GoneOpen Card", R); end; }
    } }
    var Txt: Text;
}

page 94306 "EVT GoneOpen List"
{
    PageType = List; SourceTable = "EVT GoneOpen Row"; CardPageId = "EVT GoneOpen Card";
    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(OnRec) { ApplicationArea = All; RunObject = page "EVT GoneOpen Card"; RunPageOnRec = true; }
        action(Link) { ApplicationArea = All; RunObject = page "EVT GoneOpen Card"; RunPageLink = Id = field(Id); }
        action(MView) { ApplicationArea = All; RunObject = page "EVT GoneOpen Card"; RunPageOnRec = true; RunPageMode = View; }
        action(MEdit) { ApplicationArea = All; RunObject = page "EVT GoneOpen Card"; RunPageOnRec = true; RunPageMode = Edit; }
        action(PView) { ApplicationArea = All; RunObject = page "EVT GoneOpen Card"; RunPageView = where(Id = const(1)); }
    } }
}

codeunit 94300 "EVT GoneOpen Trace"
{
    SingleInstance = true;
    var Log: Text; Mode: Text;
    procedure Start(M: Text) begin Log := ''; Mode := M; end;
    procedure SetMode(M: Text) begin Mode := M; end;
    procedure Add(L: Text) begin Log += L + ';'; end;
    procedure Clean() begin Log := ''; end;
    procedure Take(): Text begin exit(Log); end;
    procedure State(var R: Record "EVT GoneOpen Row"): Text var S: Record "EVT GoneOpen Row"; begin exit(Format(R.Id) + ' ' + Format(S.Get(R.Id), 0, 9) + ' c' + Format(R.Count())); end;
    procedure Query(var R: Record "EVT GoneOpen Row"; var Allow: Boolean)
    begin
        Add('E.query ' + State(R));
        if Mode = 'V' then Allow := false;
        if Mode = 'E' then Error('boom q');
    end;
    procedure Close(var R: Record "EVT GoneOpen Row")
    begin
        Add('E.close ' + State(R));
        if Mode = 'C' then Error('boom c');
    end;
}

codeunit 94301 "EVT GoneOpen Subs"
{
    var T: Codeunit "EVT GoneOpen Trace";

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneOpen Card", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QC(var Rec: Record "EVT GoneOpen Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;
    [EventSubscriber(ObjectType::Page, Page::"EVT GoneOpen Card", 'OnClosePageEvent', '', false, false)]
    local procedure CC(var Rec: Record "EVT GoneOpen Row") begin T.Close(Rec); end;

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneOpen PCard", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QP(var Rec: Record "EVT GoneOpen Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;
    [EventSubscriber(ObjectType::Page, Page::"EVT GoneOpen PCard", 'OnClosePageEvent', '', false, false)]
    local procedure CP(var Rec: Record "EVT GoneOpen Row") begin T.Close(Rec); end;
}

page 94303 "EVT GoneOpen Host"
{
    PageType = Card;
    actions { area(Processing) {
        action(Obj) { ApplicationArea = All; RunObject = page "EVT GoneOpen Card"; }
        action(Code) { ApplicationArea = All; trigger OnAction() var R: Record "EVT GoneOpen Row"; begin R.Get(1); Page.Run(Page::"EVT GoneOpen Card", R); end; }
        action(CodeNo) { ApplicationArea = All; trigger OnAction() begin Page.Run(Page::"EVT GoneOpen Card"); end; }
    } }
}

page 94304 "EVT GoneOpen PHost"
{
    PageType = Card;
    actions { area(Processing) {
        action(Obj) { ApplicationArea = All; RunObject = page "EVT GoneOpen PCard"; }
        action(Code) { ApplicationArea = All; trigger OnAction() var R: Record "EVT GoneOpen Row"; begin R.Get(1); Page.Run(Page::"EVT GoneOpen PCard", R); end; }
        action(CodeNo) { ApplicationArea = All; trigger OnAction() begin Page.Run(Page::"EVT GoneOpen PCard"); end; }
    } }
}
