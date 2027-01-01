// Fixtures of the GoneRowClose*Tests.al files whose codeunits are named "LT GRE * Tests": card and document pages that an
// action closes by deleting the page's row. The page triggers and the event subscribers write one line each into "LT GRE Log"
// and then do what the test chose for that place: 'tq' = the page's OnQueryClosePage, 'tc' = its OnClosePage,
// 'q' = the OnQueryClosePageEvent subscriber, 'c' = the OnClosePageEvent subscriber. "LT GRE Card B" and "LT GRE Doc B"
// have only OnClosePage; their subscribers are in the manual codeunit "LT GRE Manual".

table 90570 "LT GRE Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 90570 "LT GRE Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Veto: Boolean;
        Place: Text;
        What: Text;
        Bind: Text;
        Armed: Integer;

    // Rows rows Base*100+10, Base*100+20, ...; Row is left on the first one. Sweep first closes a page on a throwaway row,
    // twice, so that nothing of an earlier close is left when the lines start.
    procedure Init(var Row: Record "LT GRE Head"; Base: Integer; Rows: Integer; NewPlace: Text; NewWhat: Text)
    var
        I: Integer;
    begin
        Armed := 0;
        Veto := false;
        Place := '';
        Bind := '';
        Sweep();
        Sweep();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Id := Base * 100 + I * 10;
            Row.Insert();
        end;
        Row.Get(Base * 100 + 10);
        Lines := '';
        Place := NewPlace;
        What := NewWhat;
        Armed := Base;
        ClearLastError();
    end;

    local procedure Sweep()
    var
        Row: Record "LT GRE Head";
        P: TestPage "LT GRE Card";
    begin
        Row.DeleteAll();
        Row.Id := 99910;
        Row.Insert();
        P.OpenEdit();
        P.Delete.Invoke();
    end;

    // Stops every action of the triggers and subscribers.
    procedure Disarm()
    begin
        Armed := 0;
        Veto := false;
    end;

    procedure SetVeto()
    begin
        Veto := true;
    end;

    procedure SetBind(NewBind: Text)
    begin
        Bind := NewBind;
    end;

    procedure GetBind(): Text
    begin
        exit(Bind);
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Query(var Row: Record "LT GRE Head"; var AllowClose: Boolean)
    begin
        Add('E.query ' + State(Row));
        Act('q', Row);
        if Veto then
            AllowClose := false;
    end;

    procedure Closed(var Row: Record "LT GRE Head")
    begin
        Add('E.close ' + State(Row));
        Act('c', Row);
    end;

    procedure Act(Here: Text; var Row: Record "LT GRE Head")
    var
        Info: ErrorInfo;
        Zero: Integer;
        Deleted: Integer;
    begin
        if (Here <> Place) or (Armed = 0) then
            exit;
        if (Row.Id <> 0) and (Row.Id div 100 <> Armed) then
            exit;
        Deleted := Armed * 100 + 10;
        case What of
            'msg':
                Message('said in ' + Here);
            'menu':
                Add('menu=' + Format(StrMenu('a,b', 1)));
            'cf':
                Add('confirm=' + Format(Confirm('sure'), 0, 9));
            'rm':
                Add('modal=' + Format(Page.RunModal(Page::"LT GRE Other")));
            'run':
                Page.Run(Page::"LT GRE Other");
            'err':
                Error('raised in ' + Here);
            'get':
                Row.Get(Deleted);
            'mod':
                begin
                    Row.Id := Deleted;
                    Row.Modify();
                end;
            'fe':
                Row.FieldError(Id);
            'div':
                Zero := 1 div Zero;
            'info':
                begin
                    Info.Message('info raised');
                    Error(Info);
                end;
        end;
        Add('after ' + Here);
    end;

    // The row's number and whether the table still holds it.
    procedure State(var Row: Record "LT GRE Head"): Text
    var
        Stored: Record "LT GRE Head";
    begin
        exit(Format(Row.Id) + ' ' + Format(Stored.Get(Row.Id), 0, 9));
    end;

    procedure Done(Ok: Boolean)
    begin
        if Ok then
            Add('ok')
        else
            Add('raised');
        Add('err=' + GetLastErrorCode() + '|' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Lines;
        Lines := '';
        exit(Result);
    end;

    // The result line of one cell: the rows left and everything that ran.
    procedure Finish(): Text
    var
        Row: Record "LT GRE Head";
    begin
        Disarm();
        exit('rows=' + Format(Row.Count()) + ' ' + Take());
    end;
}

codeunit 90571 "LT GRE Subs"
{
    var
        Log: Codeunit "LT GRE Log";

    [EventSubscriber(ObjectType::Page, Page::"LT GRE Card", 'OnQueryClosePageEvent', '', false, false)]
    local procedure CardQuery(var Rec: Record "LT GRE Head"; var AllowClose: Boolean)
    begin
        Log.Query(Rec, AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRE Card", 'OnClosePageEvent', '', false, false)]
    local procedure CardClose(var Rec: Record "LT GRE Head")
    begin
        Log.Closed(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRE Doc", 'OnQueryClosePageEvent', '', false, false)]
    local procedure DocQuery(var Rec: Record "LT GRE Head"; var AllowClose: Boolean)
    begin
        Log.Query(Rec, AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRE Doc", 'OnClosePageEvent', '', false, false)]
    local procedure DocClose(var Rec: Record "LT GRE Head")
    begin
        Log.Closed(Rec);
    end;
}

codeunit 90572 "LT GRE Manual"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT GRE Log";

    [EventSubscriber(ObjectType::Page, Page::"LT GRE Card B", 'OnQueryClosePageEvent', '', false, false)]
    local procedure CardQuery(var Rec: Record "LT GRE Head"; var AllowClose: Boolean)
    begin
        Log.Query(Rec, AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRE Card B", 'OnClosePageEvent', '', false, false)]
    local procedure CardClose(var Rec: Record "LT GRE Head")
    begin
        Log.Closed(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRE Doc B", 'OnQueryClosePageEvent', '', false, false)]
    local procedure DocQuery(var Rec: Record "LT GRE Head"; var AllowClose: Boolean)
    begin
        Log.Query(Rec, AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRE Doc B", 'OnClosePageEvent', '', false, false)]
    local procedure DocClose(var Rec: Record "LT GRE Head")
    begin
        Log.Closed(Rec);
    end;
}

page 90580 "LT GRE Card"
{
    PageType = Card;
    SourceTable = "LT GRE Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Delete)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
            action(Again)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('again ' + Format(Rec.Id));
                end;
            }
            action(RunObj)
            {
                ApplicationArea = All;
                RunObject = page "LT GRE Other";
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('T.query ' + Format(CloseAction) + ' ' + Log.State(Rec));
        Log.Act('tq', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
        Log.Act('tc', Rec);
    end;

    var
        Log: Codeunit "LT GRE Log";
}

page 90581 "LT GRE Doc"
{
    PageType = Document;
    SourceTable = "LT GRE Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Delete)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
            action(Again)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('again ' + Format(Rec.Id));
                end;
            }
            action(RunObj)
            {
                ApplicationArea = All;
                RunObject = page "LT GRE Other";
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('T.query ' + Format(CloseAction) + ' ' + Log.State(Rec));
        Log.Act('tq', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
        Log.Act('tc', Rec);
    end;

    var
        Log: Codeunit "LT GRE Log";
}

page 90582 "LT GRE Card B"
{
    PageType = Card;
    SourceTable = "LT GRE Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Delete)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete(true);
                    if Log.GetBind() = 'unbindAction' then
                        UnbindSubscription(Manual);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if (Log.GetBind() = 'page') or (Log.GetBind() = 'unbindAction') then
            BindSubscription(Manual);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
    end;

    var
        Log: Codeunit "LT GRE Log";
        Manual: Codeunit "LT GRE Manual";
}

page 90583 "LT GRE Doc B"
{
    PageType = Document;
    SourceTable = "LT GRE Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Delete)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete(true);
                end;
            }
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
    end;

    var
        Log: Codeunit "LT GRE Log";
}

page 90584 "LT GRE Other"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
        }
    }
}
