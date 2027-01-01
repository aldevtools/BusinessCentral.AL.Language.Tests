// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-event-types
// Scope: in-scope (Cloud)
// Fixtures used: codeunit Assert
// local object: the pages under test (their triggers and the actions that open them are what the cells measure) and the subscribers to their events.
// Probe (al-runner 6924): an action deletes the only row a view shows on a page with subscribers to
//   OnQueryClosePageEvent and OnClosePageEvent. The cells set the view in twelve ways (filter, filter group 2,
//   SetTableView, SetRecord, SourceTableView) and log Rec.Id and Rec.Num in every trigger and event: with no row left,
//   Rec holds the value of a field the view filters to one value. The values were read on 28.5.
// BC versions: 27-29

table 94310 "EVT GoneFilter Row"
{
    LookupPageId = "EVT GoneFilter Card";
    fields { field(1; Id; Integer) { } field(2; Num; Integer) { } }
    keys { key(PK; Id) { } }
}

table 94311 "EVT GoneFilter PRow"
{
    
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
}

page 94307 "EVT GoneFilter Card"
{
    PageType = Card;
    SourceTable = "EVT GoneFilter Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; }
         } }
    actions { area(Processing) { action(Del) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('T.query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('T.close ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Add('agr ' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin T.Add('agcr ' + Format(Rec.Id)); end;
    procedure Hand(X: Integer) begin H := X; end;
    var T: Codeunit "EVT GoneFilter Trace"; H: Integer;
}

page 94308 "EVT GoneFilter SCard"
{
    PageType = Card;
    SourceTable = "EVT GoneFilter Row"; SourceTableView = where(Num = const(1));
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; }
         } }
    actions { area(Processing) { action(Del) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('T.query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('T.close ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Add('agr ' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin T.Add('agcr ' + Format(Rec.Id)); end;
    procedure Hand(X: Integer) begin H := X; end;
    var T: Codeunit "EVT GoneFilter Trace"; H: Integer;
}

codeunit 94303 "EVT GoneFilter Trace"
{
    SingleInstance = true;
    var Log: Text; Mode: Text;
    procedure Start(M: Text) begin Log := ''; Mode := M; end;
    procedure SetMode(M: Text) begin Mode := M; end;
    procedure Add(L: Text) begin Log += L + ';'; end;
    procedure Clean() begin Log := ''; end;
    procedure Take(): Text begin exit(Log); end;
    procedure State(var R: Record "EVT GoneFilter Row"): Text var S: Record "EVT GoneFilter Row"; begin exit(Format(R.Id) + ':' + Format(R.Num) + ' ' + Format(S.Get(R.Id), 0, 9) + ' c' + Format(R.Count())); end;
    procedure Query(var R: Record "EVT GoneFilter Row"; var Allow: Boolean)
    begin
        Add('E.query ' + State(R));
        if Mode = 'V' then Allow := false;
        if Mode = 'E' then Error('boom q');
    end;
    procedure Close(var R: Record "EVT GoneFilter Row")
    begin
        Add('E.close ' + State(R));
        if Mode = 'C' then Error('boom c');
    end;
}

codeunit 94304 "EVT GoneFilter Subs"
{
    var T: Codeunit "EVT GoneFilter Trace";

    [EventSubscriber(ObjectType::Page, Page::"EVT GoneFilter Card", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QC(var Rec: Record "EVT GoneFilter Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;
    [EventSubscriber(ObjectType::Page, Page::"EVT GoneFilter Card", 'OnClosePageEvent', '', false, false)]
    local procedure CC(var Rec: Record "EVT GoneFilter Row") begin T.Close(Rec); end;


    [EventSubscriber(ObjectType::Page, Page::"EVT GoneFilter SCard", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QS(var Rec: Record "EVT GoneFilter Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;
    [EventSubscriber(ObjectType::Page, Page::"EVT GoneFilter SCard", 'OnClosePageEvent', '', false, false)]
    local procedure CS(var Rec: Record "EVT GoneFilter Row") begin T.Close(Rec); end;
}
