// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: own objects 73410..73414, 73418, 73419
// Fixtures of XRecViewPageKindTests.al: a table, a lookup page, two cards, a list, a log and a background
//   task worker.
// local object: the triggers of these pages are what the tests measure; the table needs no trigger or subscriber of its own.

codeunit 73418 "XPV Kind Log"
{
    SingleInstance = true;

    var
        Mode: Text;
        Done: Boolean;
        HasWritten: Boolean;
        Written: Text;
        Diff: Text;
        Lost: Text;

    procedure S(F: Text; K: Text; Asc: Boolean; Marked: Boolean; G: Integer; Loaded: Boolean) R: Text
    begin
        R := F;
        if K <> 'Code' then
            R += '#' + K;
        if not Asc then
            R += '#desc';
        if Marked then
            R += '#mk';
        if G <> 0 then
            R += '#g' + Format(G);
        // Loaded is read but left out: it is a load state of the fields, not part of the view
    end;

    procedure Add2(Tag: Text; X: Text; R: Text)
    begin
        if (X <> R) and (Diff = '') then
            Diff := Tag + ' x=' + X + ' r=' + R;
        if Tag.EndsWith('*') then begin
            HasWritten := true;
            Written := R;
        end else
            if HasWritten and (R <> Written) and (Lost = '') then
                Lost := Tag + ' r=' + R;
    end;

    procedure Summary(): Text
    begin
        if Diff <> '' then
            exit('differ at ' + Diff);
        if Lost <> '' then
            exit('changed later at ' + Lost);
        if not HasWritten then
            exit('one view, no write');
        exit('one view ' + Written);
    end;

    procedure Reset()
    begin
        Mode := '';
        Done := false;
        HasWritten := false;
        Written := '';
        Diff := '';
        Lost := '';
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure Hit(Place: Text): Boolean
    begin
        if Done or (Mode = '') then
            exit(false);
        if Mode.Split(':').Get(2) <> Place then
            exit(false);
        Done := true;
        exit(true);
    end;

    procedure Act(): Text
    begin
        exit(Mode.Split(':').Get(3) + ':' + Mode.Split(':').Get(4));
    end;
}

codeunit 73419 "XPV Kind Worker"
{
    trigger OnRun()
    var
        Results: Dictionary of [Text, Text];
    begin
        if Page.GetBackgroundParameters().Get('mode') = 'fail' then
            Error('XPV Kind worker failed');
        Results.Add('r', 'done');
        Page.SetBackgroundTaskResult(Results);
    end;
}

table 73410 "XPV Kind Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "XPV Kind Pick";

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(3; K; Text[50]) { }
        field(4; Ref; Code[20]) { TableRelation = "XPV Kind Row".Code; ValidateTableRelation = false; }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
        key(K2; K) { }
    }
}

page 73411 "XPV Kind Pick"
{
    PageType = List;
    SourceTable = "XPV Kind Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 73412 "XPV Kind Card A"
{
    PageType = Card;
    SourceTable = "XPV Kind Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(KF; Rec.K)
                {
                    ApplicationArea = All;
                }
                field(Nm; Rec.Name)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('IN', XS, RS);
        if Log.Hit('IN') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('IN*', XS, RS);
        end;
    end;
    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('OO', XS, RS);
    end;
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('FR', XS, RS);
        if Log.Hit('FR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('FR*', XS, RS);
        end;
        exit(Rec.Find(Which));
    end;
    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('NX', XS, RS);
        if Log.Hit('NX') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('NX*', XS, RS);
        end;
        exit(Rec.Next(Steps));
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('GR', XS, RS);
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('CR', XS, RS);
    end;
    trigger OnClosePage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('CL', XS, RS);
    end;
}
page 73413 "XPV Kind List A"
{
    PageType = List;
    SourceTable = "XPV Kind Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CodeF; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(KF; Rec.K)
                {
                    ApplicationArea = All;
                }
                field(Nm; Rec.Name)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('IN', XS, RS);
        if Log.Hit('IN') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('IN*', XS, RS);
        end;
    end;
    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('OO', XS, RS);
    end;
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('FR', XS, RS);
        if Log.Hit('FR') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('FR*', XS, RS);
        end;
        exit(Rec.Find(Which));
    end;
    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('NX', XS, RS);
        if Log.Hit('NX') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('NX*', XS, RS);
        end;
        exit(Rec.Next(Steps));
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('GR', XS, RS);
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('CR', XS, RS);
    end;
    trigger OnClosePage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('CL', XS, RS);
    end;
}
page 73414 "XPV Kind Card B"
{
    PageType = Card;
    SourceTable = "XPV Kind Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(KF; Rec.K)
                {
                    ApplicationArea = All;
                }
                field(Nm; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field(RefF; Rec.Ref)
                {
                    ApplicationArea = All;

                    trigger OnAfterLookup(Selected: RecordRef)
                    var
                        Log: Codeunit "XPV Kind Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                        Log.Add2('AL', XS, RS);
                        if Log.Hit('AL') then begin
                            case Log.Act() of
                                'x:setrange':
                                    xRec.SetRange(K, 'K');
                                'x:setkey':
                                    xRec.SetCurrentKey(K);
                                'r:setrange':
                                    Rec.SetRange(K, 'K');
                                'r:setkey':
                                    Rec.SetCurrentKey(K);
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
                            Log.Add2('AL*', XS, RS);
                        end;
                    end;
                }
                field(ML; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field(MA; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field(MD; Rec.Name)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(BgOk)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Args: Dictionary of [Text, Text];
                    TaskId: Integer;
                begin
                    Args.Add('mode', 'ok');
                    CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"XPV Kind Worker", Args);
                end;
            }
            action(BgFail)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Args: Dictionary of [Text, Text];
                    TaskId: Integer;
                begin
                    Args.Add('mode', 'fail');
                    CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"XPV Kind Worker", Args);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('OO', XS, RS);
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('GR', XS, RS);
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('CR', XS, RS);
    end;
    trigger OnClosePage()
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('CL', XS, RS);
    end;
    trigger OnPageBackgroundTaskCompleted(TaskId: Integer; Results: Dictionary of [Text, Text])
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('BC', XS, RS);
        if Log.Hit('BC') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('BC*', XS, RS);
        end;
    end;
    trigger OnPageBackgroundTaskError(TaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    var
        Log: Codeunit "XPV Kind Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
        Log.Add2('BE', XS, RS);
        if Log.Hit('BE') then begin
            case Log.Act() of
                'x:setrange':
                    xRec.SetRange(K, 'K');
                'x:setkey':
                    xRec.SetCurrentKey(K);
                'r:setrange':
                    Rec.SetRange(K, 'K');
                'r:setkey':
                    Rec.SetCurrentKey(K);
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), true, false, 0, false);
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), true, false, 0, false);
            Log.Add2('BE*', XS, RS);
        end;
        IsHandled := true;
    end;
}
