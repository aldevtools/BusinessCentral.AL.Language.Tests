// Fixtures of codeunit "SKR Subform After Action" (89043). Hosts: "SKR H0".."SKR H2" have row triggers and differ in the part
// (no row triggers, OnAfterGetCurrRecord, OnAfterGetRecord); "SKR B0".."SKR B2" are the same hosts without row triggers; "SKR K0"
// and "SKR K3" hold a Provider chain Lines - PB - PC.
codeunit 89040 "SKR Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry + ' ');
    end;

    procedure Reset()
    begin
        Clear(Entries);
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;
}

codeunit 89041 "SKR Switch"
{
    SingleInstance = true;

    var
        Edit: Text;
        Ending: Text;
        Call: Text;

    procedure Set(NewEdit: Text; NewEnding: Text; NewCall: Text)
    begin
        Edit := NewEdit;
        Ending := NewEnding;
        Call := NewCall;
    end;

    procedure GetEdit(): Text
    begin
        exit(Edit);
    end;

    procedure GetCall(): Text
    begin
        exit(Call);
    end;

    procedure Finish()
    begin
        case Ending of
            'q':
                Error('');
            'x':
                Error('x');
        end;
    end;
}

table 89040 "SKR Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Descr; Text[30]) { }
        field(3; "Link Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 89041 "SKR Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Doc No."; Code[10]) { }
        field(5; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

table 89042 "SKR B"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "No."; Integer) { }
    }

    keys
    {
        key(PK; "Line No.", "No.") { Clustered = true; }
    }
}

table 89043 "SKR C"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "No."; Integer) { }
        field(3; No2; Integer) { }
    }

    keys
    {
        key(PK; "Line No.", "No.", No2) { Clustered = true; }
    }
}

codeunit 89042 "SKR Data"
{
    // Hosts D1 and D3, each linked to its own number. D1 lines 100,200,300.
    // Kind 1: D2 has Above lines 10,20,.. and 210,220,230. Kind 4: D2 has 150,250,350. Kind 2: D2 has 210,220,230 plus child rows.
    // Kind 5: D1 has Above lines 101.. before 200 and 300; D2 has 210,220,230.
    procedure Make(Kind: Integer; Above: Integer)
    var
        Doc: Record "SKR Doc";
        Line: Record "SKR Line";
        B: Record "SKR B";
        C: Record "SKR C";
        i: Integer;
    begin
        Doc.DeleteAll();
        Line.DeleteAll();
        B.DeleteAll();
        C.DeleteAll();
        Doc."No." := 'D1';
        Doc."Link Code" := 'D1';
        Doc.Insert();
        Doc."No." := 'D3';
        Doc."Link Code" := 'D3';
        Doc.Insert();
        if Kind = 5 then begin
            for i := 1 to Above do
                Add('D1', 100 + i);
            Add('D1', 200);
            Add('D1', 300);
        end else
            for i := 1 to 3 do
                Add('D1', i * 100);
        case Kind of
            1:
                begin
                    for i := 1 to Above do
                        Add('D2', i * 10);
                    for i := 1 to 3 do
                        Add('D2', 200 + i * 10);
                end;
            2, 5:
                for i := 1 to 3 do
                    Add('D2', 200 + i * 10);
            4:
                for i := 1 to 3 do
                    Add('D2', 50 + i * 100);
        end;
        if Kind = 2 then
            if Line.FindSet() then
                repeat
                    for i := 1 to 2 do begin
                        B."Line No." := Line."Line No.";
                        B."No." := i;
                        B.Insert();
                        C."Line No." := Line."Line No.";
                        C."No." := i;
                        C.No2 := 1;
                        C.Insert();
                        C.No2 := 2;
                        C.Insert();
                    end;
                until Line.Next() = 0;
        Commit();
    end;

    local procedure Add(DocNo: Code[10]; LineNo: Integer)
    var
        Line: Record "SKR Line";
    begin
        Line."Line No." := LineNo;
        Line."Doc No." := DocNo;
        Line.Insert();
    end;

    procedure Changed() Result: Text
    var
        Line: Record "SKR Line";
    begin
        Line.SetFilter(Descr, '<>%1', '');
        if Line.FindSet() then
            repeat
                Result += Format(Line."Line No.") + ':' + Line.Descr + ';';
            until Line.Next() = 0;
    end;

    procedure Link(): Text
    var
        Doc: Record "SKR Doc";
    begin
        Doc.Get('D1');
        exit(Doc."Link Code");
    end;
}

page 89040 "SKR P0"
{
    PageType = ListPart;
    SourceTable = "SKR Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    procedure GetKey(): Text
    begin
        exit(Rec."Doc No." + '/' + Format(Rec."Line No."));
    end;

    procedure GetRec(var Line: Record "SKR Line")
    begin
        CurrPage.GetRecord(Line);
    end;

    procedure Sel(var Line: Record "SKR Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

    procedure Change()
    begin
        Rec.Descr := 'Z';
        Rec.Modify();
    end;
}

page 89041 "SKR P1"
{
    PageType = ListPart;
    SourceTable = "SKR Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c' + Format(Rec."Line No.") + Rec.Descr);
    end;

    var
        Log: Codeunit "SKR Log";

    procedure GetKey(): Text
    begin
        exit(Rec."Doc No." + '/' + Format(Rec."Line No."));
    end;

    procedure GetRec(var Line: Record "SKR Line")
    begin
        CurrPage.GetRecord(Line);
    end;

    procedure Sel(var Line: Record "SKR Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

    procedure Change()
    begin
        Rec.Descr := 'Z';
        Rec.Modify();
    end;
}

page 89042 "SKR P2"
{
    PageType = ListPart;
    SourceTable = "SKR Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('r' + Format(Rec."Line No.") + Rec.Descr);
    end;

    var
        Log: Codeunit "SKR Log";

    procedure GetKey(): Text
    begin
        exit(Rec."Doc No." + '/' + Format(Rec."Line No."));
    end;

    procedure GetRec(var Line: Record "SKR Line")
    begin
        CurrPage.GetRecord(Line);
    end;

    procedure Sel(var Line: Record "SKR Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

    procedure Change()
    begin
        Rec.Descr := 'Z';
        Rec.Modify();
    end;
}

page 89043 "SKR P3"
{
    PageType = ListPart;
    SourceTable = "SKR Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Descr; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('r' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SKR Log";
}

page 89044 "SKR PB"
{
    PageType = ListPart;
    SourceTable = "SKR B";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('br' + Format(Rec."Line No.") + '.' + Format(Rec."No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('bc' + Format(Rec."Line No.") + '.' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "SKR Log";
}

page 89045 "SKR PC"
{
    PageType = ListPart;
    SourceTable = "SKR C";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(No2; Rec.No2) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('cr' + Format(Rec."Line No.") + '.' + Format(Rec."No.") + '.' + Format(Rec.No2));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('cc' + Format(Rec."Line No.") + '.' + Format(Rec."No.") + '.' + Format(Rec.No2));
    end;

    var
        Log: Codeunit "SKR Log";
}

page 89046 "SKR H0"
{
    PageType = Document;
    SourceTable = "SKR Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "SKR P0") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); if Cfg.GetCall() = 'C' then Commit(); Error('boom'); end; }
            action(NoB) { ApplicationArea = All; }
            action(NoA) { ApplicationArea = All; }
            action(ActQ) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Error(''); end; }
            action(Call)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "SKR Line";
                begin
                    Log.Add('A');
                    case Cfg.GetCall() of
                        'K':
                            Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                        'R':
                            begin
                                CurrPage.Lines.Page.GetRec(L);
                                Log.Add('R=' + L."Doc No." + '/' + Format(L."Line No."));
                            end;
                        'S':
                            begin
                                CurrPage.Lines.Page.Sel(L);
                                Log.Add('S=' + L.GetFilters() + ' n=' + Format(L.Count()));
                                if L.FindFirst() then
                                    Log.Add('first=' + Format(L."Line No."));
                            end;
                        'M':
                            CurrPage.Lines.Page.Change();
                        'U':
                            CurrPage.Lines.Page.Update(false);
                        'H':
                            begin
                                CurrPage.Update(false);
                                Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                            end;
                        'T':
                            begin
                                CurrPage.Update(true);
                                Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                            end;
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HR' + Rec."No." + '/' + Rec."Link Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC' + Rec."No." + '/' + Rec."Link Code");
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('HM' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "SKR Log";
        Cfg: Codeunit "SKR Switch";
}

page 89047 "SKR H1"
{
    PageType = Document;
    SourceTable = "SKR Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "SKR P1") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); if Cfg.GetCall() = 'C' then Commit(); Error('boom'); end; }
            action(NoB) { ApplicationArea = All; }
            action(NoA) { ApplicationArea = All; }
            action(ActQ) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Error(''); end; }
            action(Call)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "SKR Line";
                begin
                    Log.Add('A');
                    case Cfg.GetCall() of
                        'K':
                            Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                        'R':
                            begin
                                CurrPage.Lines.Page.GetRec(L);
                                Log.Add('R=' + L."Doc No." + '/' + Format(L."Line No."));
                            end;
                        'S':
                            begin
                                CurrPage.Lines.Page.Sel(L);
                                Log.Add('S=' + L.GetFilters() + ' n=' + Format(L.Count()));
                                if L.FindFirst() then
                                    Log.Add('first=' + Format(L."Line No."));
                            end;
                        'M':
                            CurrPage.Lines.Page.Change();
                        'U':
                            CurrPage.Lines.Page.Update(false);
                        'H':
                            begin
                                CurrPage.Update(false);
                                Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                            end;
                        'T':
                            begin
                                CurrPage.Update(true);
                                Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                            end;
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HR' + Rec."No." + '/' + Rec."Link Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC' + Rec."No." + '/' + Rec."Link Code");
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('HM' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "SKR Log";
        Cfg: Codeunit "SKR Switch";
}

page 89048 "SKR H2"
{
    PageType = Document;
    SourceTable = "SKR Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "SKR P2") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); if Cfg.GetCall() = 'C' then Commit(); Error('boom'); end; }
            action(NoB) { ApplicationArea = All; }
            action(NoA) { ApplicationArea = All; }
            action(ActQ) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Error(''); end; }
            action(Call)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    L: Record "SKR Line";
                begin
                    Log.Add('A');
                    case Cfg.GetCall() of
                        'K':
                            Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                        'R':
                            begin
                                CurrPage.Lines.Page.GetRec(L);
                                Log.Add('R=' + L."Doc No." + '/' + Format(L."Line No."));
                            end;
                        'S':
                            begin
                                CurrPage.Lines.Page.Sel(L);
                                Log.Add('S=' + L.GetFilters() + ' n=' + Format(L.Count()));
                                if L.FindFirst() then
                                    Log.Add('first=' + Format(L."Line No."));
                            end;
                        'M':
                            CurrPage.Lines.Page.Change();
                        'U':
                            CurrPage.Lines.Page.Update(false);
                        'H':
                            begin
                                CurrPage.Update(false);
                                Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                            end;
                        'T':
                            begin
                                CurrPage.Update(true);
                                Log.Add('K=' + CurrPage.Lines.Page.GetKey());
                            end;
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HR' + Rec."No." + '/' + Rec."Link Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC' + Rec."No." + '/' + Rec."Link Code");
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('HM' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "SKR Log";
        Cfg: Codeunit "SKR Switch";
}

page 89049 "SKR K0"
{
    PageType = Document;
    SourceTable = "SKR Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "SKR P0") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
            part(PB; "SKR PB") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line No." = field("Line No."); }
            part(PC; "SKR PC") { ApplicationArea = All; Provider = PB; SubPageLink = "Line No." = field("Line No."), "No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); if Cfg.GetCall() = 'C' then Commit(); Error('boom'); end; }
            action(Ok) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); end; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC' + Rec."No." + '/' + Rec."Link Code");
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('HM' + Rec."No.");
        Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "SKR Log";
        Cfg: Codeunit "SKR Switch";
}

page 89050 "SKR K3"
{
    PageType = Document;
    SourceTable = "SKR Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "SKR P3") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
            part(PB; "SKR PB") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line No." = field("Line No."); }
            part(PC; "SKR PC") { ApplicationArea = All; Provider = PB; SubPageLink = "Line No." = field("Line No."), "No." = field("No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fail) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); if Cfg.GetCall() = 'C' then Commit(); Error('boom'); end; }
            action(Ok) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); end; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC' + Rec."No." + '/' + Rec."Link Code");
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('HM' + Rec."No.");
        Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "SKR Log";
        Cfg: Codeunit "SKR Switch";
}

page 89051 "SKR B0"
{
    PageType = Document;
    SourceTable = "SKR Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "SKR P0") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NoB) { ApplicationArea = All; }
            action(NoA) { ApplicationArea = All; }
            action(ActQ) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Error(''); end; }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('HM' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "SKR Log";
        Cfg: Codeunit "SKR Switch";
}

page 89052 "SKR B1"
{
    PageType = Document;
    SourceTable = "SKR Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "SKR P1") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NoB) { ApplicationArea = All; }
            action(NoA) { ApplicationArea = All; }
            action(ActQ) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Error(''); end; }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('HM' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "SKR Log";
        Cfg: Codeunit "SKR Switch";
}

page 89053 "SKR B2"
{
    PageType = Document;
    SourceTable = "SKR Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            field("Link Code"; Rec."Link Code") { ApplicationArea = All; }
            part(Lines; "SKR P2") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link Code"); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NoB) { ApplicationArea = All; }
            action(NoA) { ApplicationArea = All; }
            action(ActQ) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); Error(''); end; }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('HM' + Rec."No.");
        if Cfg.GetEdit() = 'm' then
            Rec."Link Code" := 'D2';
    end;

    var
        Log: Codeunit "SKR Log";
        Cfg: Codeunit "SKR Switch";
}

pageextension 89040 "SKR H0 Ext" extends "SKR H0"
{
    actions
    {
        modify(NoB)
        {
            trigger OnBeforeAction()
            begin
                XLog.Add('F');
                XCfg.Finish();
            end;
        }
        modify(NoA)
        {
            trigger OnAfterAction()
            begin
                XLog.Add('G');
                XCfg.Finish();
            end;
        }
    }

    var
        XLog: Codeunit "SKR Log";
        XCfg: Codeunit "SKR Switch";
}

pageextension 89041 "SKR H1 Ext" extends "SKR H1"
{
    actions
    {
        modify(NoB)
        {
            trigger OnBeforeAction()
            begin
                XLog.Add('F');
                XCfg.Finish();
            end;
        }
        modify(NoA)
        {
            trigger OnAfterAction()
            begin
                XLog.Add('G');
                XCfg.Finish();
            end;
        }
    }

    var
        XLog: Codeunit "SKR Log";
        XCfg: Codeunit "SKR Switch";
}

pageextension 89042 "SKR H2 Ext" extends "SKR H2"
{
    actions
    {
        modify(NoB)
        {
            trigger OnBeforeAction()
            begin
                XLog.Add('F');
                XCfg.Finish();
            end;
        }
        modify(NoA)
        {
            trigger OnAfterAction()
            begin
                XLog.Add('G');
                XCfg.Finish();
            end;
        }
    }

    var
        XLog: Codeunit "SKR Log";
        XCfg: Codeunit "SKR Switch";
}

pageextension 89043 "SKR B0 Ext" extends "SKR B0"
{
    actions
    {
        modify(NoB)
        {
            trigger OnBeforeAction()
            begin
                XLog.Add('F');
                XCfg.Finish();
            end;
        }
        modify(NoA)
        {
            trigger OnAfterAction()
            begin
                XLog.Add('G');
                XCfg.Finish();
            end;
        }
    }

    var
        XLog: Codeunit "SKR Log";
        XCfg: Codeunit "SKR Switch";
}

pageextension 89044 "SKR B1 Ext" extends "SKR B1"
{
    actions
    {
        modify(NoB)
        {
            trigger OnBeforeAction()
            begin
                XLog.Add('F');
                XCfg.Finish();
            end;
        }
        modify(NoA)
        {
            trigger OnAfterAction()
            begin
                XLog.Add('G');
                XCfg.Finish();
            end;
        }
    }

    var
        XLog: Codeunit "SKR Log";
        XCfg: Codeunit "SKR Switch";
}

pageextension 89045 "SKR B2 Ext" extends "SKR B2"
{
    actions
    {
        modify(NoB)
        {
            trigger OnBeforeAction()
            begin
                XLog.Add('F');
                XCfg.Finish();
            end;
        }
        modify(NoA)
        {
            trigger OnAfterAction()
            begin
                XLog.Add('G');
                XCfg.Finish();
            end;
        }
    }

    var
        XLog: Codeunit "SKR Log";
        XCfg: Codeunit "SKR Switch";
}
