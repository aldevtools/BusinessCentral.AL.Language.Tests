// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: none
// Probe: written against al-runner issue 6924. What a Page variable holds after its RunModal ends in an error: page
// global, page extension global, LookupMode, Editable, Caption, GetRecord, OnInit. One fact per test.
// Support app: the page's app of the two-extension cells.

codeunit 84964 "LT PVC Trace"
{
    SingleInstance = true;

    var
        T: Text;
        Refuse: Text;
        Fail: Text;

    procedure Reset(NewRefuse: Text; NewFail: Text)
    begin
        T := '';
        Refuse := NewRefuse;
        Fail := NewFail;
    end;

    procedure Site(S: Text): Boolean
    begin
        T += S + ';';
        if S = Fail then
            Error('ERR_' + S);
        exit(S <> Refuse);
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;
}

page 84978 "LT PVC Two CA"
{
    PageType = Card;
    SourceTable = Integer;
    SourceTableView = where(Number = const(1));

    layout
    {
        area(content)
        {
            field(PK; Rec.Number) { ApplicationArea = All; }
        }
    }

    var
        Trace: Codeunit "LT PVC Trace";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Trace.Site('q'));
    end;

    trigger OnClosePage()
    begin
        Trace.Site('c');
    end;
}

pageextension 84978 "LT PVC Two CA X" extends "LT PVC Two CA"
{
    var
        XG: Integer;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(LTPvcTrace.Site('qx'));
    end;

    trigger OnClosePage()
    begin
        LTPvcTrace.Site('cx');
    end;

    procedure LTPvcSetXG(N: Integer)
    begin
        XG := N;
    end;

    procedure LTPvcGetXG(): Integer
    begin
        exit(XG);
    end;

    var
        LTPvcTrace: Codeunit "LT PVC Trace";
}

page 84979 "LT PVC Two LI"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableView = where(Number = const(1));

    layout
    {
        area(content)
        {
            repeater(R)
            {
                field(PK; Rec.Number) { ApplicationArea = All; }
            }
        }
    }

    var
        Trace: Codeunit "LT PVC Trace";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Trace.Site('q'));
    end;

    trigger OnClosePage()
    begin
        Trace.Site('c');
    end;
}

pageextension 84979 "LT PVC Two LI X" extends "LT PVC Two LI"
{
    var
        XG: Integer;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(LTPvcTrace.Site('qx'));
    end;

    trigger OnClosePage()
    begin
        LTPvcTrace.Site('cx');
    end;

    procedure LTPvcSetXG(N: Integer)
    begin
        XG := N;
    end;

    procedure LTPvcGetXG(): Integer
    begin
        exit(XG);
    end;

    var
        LTPvcTrace: Codeunit "LT PVC Trace";
}
