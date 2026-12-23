// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: none (declares the pages of PageVarClearedTests.al)
// Probe: written against al-runner issue 6924. What a Page variable holds after its RunModal ends in an error: page
// global, page extension global, LookupMode, Editable, Caption, GetRecord, OnInit. One fact per test.

table 84960 "LT PVC Row"
{
    fields
    {
        field(1; PK; Integer) { }
    }
    keys
    {
        key(K; PK) { Clustered = true; }
    }
}

codeunit 84961 "LT PVC Cfg"
{
    SingleInstance = true;

    var
        Src: Text;
        Inits: Integer;
        Runs: Integer;

    procedure Reset()
    begin
        Src := '';
        Inits := 0;
        Runs := 0;
    end;

    procedure HandlerRan()
    begin
        Runs += 1;
    end;

    procedure HandlerRuns(): Integer
    begin
        exit(Runs);
    end;

    procedure SetSource(S: Text)
    begin
        Src := S;
    end;

    procedure Source(): Text
    begin
        exit(Src);
    end;

    procedure Init()
    begin
        Inits += 1;
    end;

    procedure InitCount(): Integer
    begin
        exit(Inits);
    end;

    procedure Raise(S: Text)
    begin
        if Src = S then
            Error('ERR_' + S);
    end;
}

page 84970 "LT PVC SD"
{
    PageType = StandardDialog;
    SourceTable = "LT PVC Row";

    layout
    {
        area(content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(processing)
        {
            action(Boom)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ERR_ACT');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "LT PVC Cfg";
        G: Integer;

    trigger OnInit()
    begin
        Cfg.Init();
        Cfg.Raise('INIT');
    end;

    trigger OnOpenPage()
    begin
        Cfg.Raise('OPEN');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Cfg.Raise('FIND');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Raise('AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Raise('AGCR');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Raise('QUERY');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Raise('CLOSE');
    end;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

pageextension 84970 "LT PVC SD Ext" extends "LT PVC SD"
{
    var
        X: Integer;

    procedure LTPvcSetX(N: Integer)
    begin
        X := N;
    end;

    procedure LTPvcGetX(): Integer
    begin
        exit(X);
    end;
}

page 84971 "LT PVC NP"
{
    PageType = NavigatePage;
    SourceTable = "LT PVC Row";

    layout
    {
        area(content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(processing)
        {
            action(Boom)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ERR_ACT');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "LT PVC Cfg";
        G: Integer;

    trigger OnInit()
    begin
        Cfg.Init();
        Cfg.Raise('INIT');
    end;

    trigger OnOpenPage()
    begin
        Cfg.Raise('OPEN');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Cfg.Raise('FIND');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Raise('AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Raise('AGCR');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Raise('QUERY');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Raise('CLOSE');
    end;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

pageextension 84971 "LT PVC NP Ext" extends "LT PVC NP"
{
    var
        X: Integer;

    procedure LTPvcSetX(N: Integer)
    begin
        X := N;
    end;

    procedure LTPvcGetX(): Integer
    begin
        exit(X);
    end;
}

page 84972 "LT PVC CD"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT PVC Row";

    layout
    {
        area(content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(processing)
        {
            action(Boom)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ERR_ACT');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "LT PVC Cfg";
        G: Integer;

    trigger OnInit()
    begin
        Cfg.Init();
        Cfg.Raise('INIT');
    end;

    trigger OnOpenPage()
    begin
        Cfg.Raise('OPEN');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Cfg.Raise('FIND');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Raise('AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Raise('AGCR');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Raise('QUERY');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Raise('CLOSE');
    end;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

pageextension 84972 "LT PVC CD Ext" extends "LT PVC CD"
{
    var
        X: Integer;

    procedure LTPvcSetX(N: Integer)
    begin
        X := N;
    end;

    procedure LTPvcGetX(): Integer
    begin
        exit(X);
    end;
}

page 84973 "LT PVC CA"
{
    PageType = Card;
    SourceTable = "LT PVC Row";

    layout
    {
        area(content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(processing)
        {
            action(Boom)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ERR_ACT');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "LT PVC Cfg";
        G: Integer;

    trigger OnInit()
    begin
        Cfg.Init();
        Cfg.Raise('INIT');
    end;

    trigger OnOpenPage()
    begin
        Cfg.Raise('OPEN');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Cfg.Raise('FIND');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Raise('AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Raise('AGCR');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Raise('QUERY');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Raise('CLOSE');
    end;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

pageextension 84973 "LT PVC CA Ext" extends "LT PVC CA"
{
    var
        X: Integer;

    procedure LTPvcSetX(N: Integer)
    begin
        X := N;
    end;

    procedure LTPvcGetX(): Integer
    begin
        exit(X);
    end;
}

page 84974 "LT PVC LI"
{
    PageType = List;
    SourceTable = "LT PVC Row";

    layout
    {
        area(content)
        {
            repeater(R)
            {
                field(PK; Rec.PK) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(Boom)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ERR_ACT');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "LT PVC Cfg";
        G: Integer;

    trigger OnInit()
    begin
        Cfg.Init();
        Cfg.Raise('INIT');
    end;

    trigger OnOpenPage()
    begin
        Cfg.Raise('OPEN');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Cfg.Raise('FIND');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Raise('AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Raise('AGCR');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Raise('QUERY');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Raise('CLOSE');
    end;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

pageextension 84974 "LT PVC LI Ext" extends "LT PVC LI"
{
    var
        X: Integer;

    procedure LTPvcSetX(N: Integer)
    begin
        X := N;
    end;

    procedure LTPvcGetX(): Integer
    begin
        exit(X);
    end;
}

page 84975 "LT PVC LP"
{
    PageType = ListPlus;
    SourceTable = "LT PVC Row";

    layout
    {
        area(content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(processing)
        {
            action(Boom)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ERR_ACT');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "LT PVC Cfg";
        G: Integer;

    trigger OnInit()
    begin
        Cfg.Init();
        Cfg.Raise('INIT');
    end;

    trigger OnOpenPage()
    begin
        Cfg.Raise('OPEN');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Cfg.Raise('FIND');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Raise('AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Raise('AGCR');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Raise('QUERY');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Raise('CLOSE');
    end;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

pageextension 84975 "LT PVC LP Ext" extends "LT PVC LP"
{
    var
        X: Integer;

    procedure LTPvcSetX(N: Integer)
    begin
        X := N;
    end;

    procedure LTPvcGetX(): Integer
    begin
        exit(X);
    end;
}

page 84976 "LT PVC DO"
{
    PageType = Document;
    SourceTable = "LT PVC Row";

    layout
    {
        area(content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(processing)
        {
            action(Boom)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ERR_ACT');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "LT PVC Cfg";
        G: Integer;

    trigger OnInit()
    begin
        Cfg.Init();
        Cfg.Raise('INIT');
    end;

    trigger OnOpenPage()
    begin
        Cfg.Raise('OPEN');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Cfg.Raise('FIND');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Raise('AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Raise('AGCR');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Raise('QUERY');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Raise('CLOSE');
    end;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

pageextension 84976 "LT PVC DO Ext" extends "LT PVC DO"
{
    var
        X: Integer;

    procedure LTPvcSetX(N: Integer)
    begin
        X := N;
    end;

    procedure LTPvcGetX(): Integer
    begin
        exit(X);
    end;
}

page 84977 "LT PVC WS"
{
    PageType = Worksheet;
    SourceTable = "LT PVC Row";

    layout
    {
        area(content)
        {
            repeater(R)
            {
                field(PK; Rec.PK) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(Boom)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Error('ERR_ACT');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "LT PVC Cfg";
        G: Integer;

    trigger OnInit()
    begin
        Cfg.Init();
        Cfg.Raise('INIT');
    end;

    trigger OnOpenPage()
    begin
        Cfg.Raise('OPEN');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Cfg.Raise('FIND');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Raise('AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Raise('AGCR');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Raise('QUERY');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Raise('CLOSE');
    end;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

pageextension 84977 "LT PVC WS Ext" extends "LT PVC WS"
{
    var
        X: Integer;

    procedure LTPvcSetX(N: Integer)
    begin
        X := N;
    end;

    procedure LTPvcGetX(): Integer
    begin
        exit(X);
    end;
}
