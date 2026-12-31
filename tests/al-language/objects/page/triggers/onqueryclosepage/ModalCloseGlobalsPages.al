// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: none
// Probe: al-runner issue 6924. Objects of ModalCloseGlobalsTests.al, ModalCloseErrorKindsTests.al and ModalCloseScopeTests.al.
// A table, a counter codeunit, one SingleInstance configuration and log codeunit per test codeunit, the pages under test and their subscribers.

table 70010 "LT MCG Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[100]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

page 70050 "LT MCG Globals"
{
    PageType = Card;
    SourceTable = "LT MCG Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Change('O');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        if not Cfg.IsOwner('P') then
            exit(true);
        Cfg.Note('P.q');
        if Cfg.Changes('Q') then
            Change('Q');
        if Cfg.Closes('EQ') then
            Error('boomQ');
        exit(not Cfg.Closes('R'));
    end;

    trigger OnClosePage()
    begin
        if not Cfg.IsOwner('P') then
            exit;
        Cfg.Note('P.c');
        if Cfg.Changes('C') then
            Change('C');
        if Cfg.Closes('EC') then
            Error('boomC');
    end;

    procedure Share(var L: List of [Text]; var D: Dictionary of [Integer, Text]; var J: JsonObject; var C: Codeunit "LT MCG Counter")
    begin
        GList := L;
        GDict := D;
        GJson := J;
        GCu := C;
    end;

    procedure Change(Tag: Text)
    begin
        GInt += 1;
        GText += Tag;
        GRec."No." := CopyStr(Tag, 1, 20);
        GRec.Name += Tag;
        GRec.SetFilter(Name, GText);
        GTmp.Reset();
        GTmp."No." := Format(GTmp.Count() + 1);
        GTmp.Name := CopyStr(Tag, 1, 100);
        GTmp.Insert();
        GList.Add(Tag);
        GDict.Set(GDict.Count() + 1, Tag);
        GArr[1] += Tag;
        GCu.Add(Tag);
        GJson.Add('k' + Format(GJson.Keys().Count() + 1), Tag);
    end;

    procedure Dump(): Text
    var
        S: Text;
        V: Text;
        K: Integer;
        J: Text;
    begin
        S := 'int=' + Format(GInt) + ' text=' + GText + ' rec=' + GRec."No." + '/' + GRec.Name + '/' + GRec.GetFilter(Name);
        S += ' tmp=';
        GTmp.Reset();
        if GTmp.FindSet() then
            repeat
                S += GTmp.Name;
            until GTmp.Next() = 0;
        S += ' list=';
        foreach V in GList do
            S += V;
        S += ' dict=';
        foreach K in GDict.Keys() do
            S += GDict.Get(K);
        GJson.WriteTo(J);
        S += ' arr=' + GArr[1] + ' cu=' + GCu.Get() + ' json=' + J;
        exit(S);
    end;

    var
        Cfg: Codeunit "LT MCG Cfg";
        GInt: Integer;
        GText: Text;
        GRec: Record "LT MCG Row";
        GTmp: Record "LT MCG Row" temporary;
        GList: List of [Text];
        GDict: Dictionary of [Integer, Text];
        GArr: array[3] of Text;
        GCu: Codeunit "LT MCG Counter";
        GJson: JsonObject;
}

pageextension 70030 "LT MCG Globals X" extends "LT MCG Globals"
{
    trigger OnOpenPage()
    begin
        XChange('O');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        if not Cfg.IsOwner('X') then
            exit(true);
        Cfg.Note('X.q');
        if Cfg.Changes('Q') then
            XChange('Q');
        if Cfg.Closes('EQ') then
            Error('boomQ');
        exit(not Cfg.Closes('R'));
    end;

    trigger OnClosePage()
    begin
        if not Cfg.IsOwner('X') then
            exit;
        Cfg.Note('X.c');
        if Cfg.Changes('C') then
            XChange('C');
        if Cfg.Closes('EC') then
            Error('boomC');
    end;

    procedure XShare(var L: List of [Text]; var D: Dictionary of [Integer, Text]; var J: JsonObject; var C: Codeunit "LT MCG Counter")
    begin
        GList := L;
        GDict := D;
        GJson := J;
        GCu := C;
    end;

    procedure XChange(Tag: Text)
    begin
        GInt += 1;
        GText += Tag;
        GRec."No." := CopyStr(Tag, 1, 20);
        GRec.Name += Tag;
        GRec.SetFilter(Name, GText);
        GTmp.Reset();
        GTmp."No." := Format(GTmp.Count() + 1);
        GTmp.Name := CopyStr(Tag, 1, 100);
        GTmp.Insert();
        GList.Add(Tag);
        GDict.Set(GDict.Count() + 1, Tag);
        GArr[1] += Tag;
        GCu.Add(Tag);
        GJson.Add('k' + Format(GJson.Keys().Count() + 1), Tag);
    end;

    procedure XDump(): Text
    var
        S: Text;
        V: Text;
        K: Integer;
        J: Text;
    begin
        S := 'int=' + Format(GInt) + ' text=' + GText + ' rec=' + GRec."No." + '/' + GRec.Name + '/' + GRec.GetFilter(Name);
        S += ' tmp=';
        GTmp.Reset();
        if GTmp.FindSet() then
            repeat
                S += GTmp.Name;
            until GTmp.Next() = 0;
        S += ' list=';
        foreach V in GList do
            S += V;
        S += ' dict=';
        foreach K in GDict.Keys() do
            S += GDict.Get(K);
        GJson.WriteTo(J);
        S += ' arr=' + GArr[1] + ' cu=' + GCu.Get() + ' json=' + J;
        exit(S);
    end;

    var
        Cfg: Codeunit "LT MCG Cfg";
        GInt: Integer;
        GText: Text;
        GRec: Record "LT MCG Row";
        GTmp: Record "LT MCG Row" temporary;
        GList: List of [Text];
        GDict: Dictionary of [Integer, Text];
        GArr: array[3] of Text;
        GCu: Codeunit "LT MCG Counter";
        GJson: JsonObject;
}

page 70051 "LT MCG Host"
{
    PageType = Card;
    SourceTable = "LT MCG Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(A; "LT MCG Part A") { ApplicationArea = All; }
            part(B; "LT MCG Part B") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Note('H.o');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Hit('H', 'q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H', 'c');
    end;

    var
        Cfg: Codeunit "LT MCG Err Cfg";
}

pageextension 70031 "LT MCG Host X" extends "LT MCG Host"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Hit('X', 'q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('X', 'c');
    end;

    var
        Cfg: Codeunit "LT MCG Err Cfg";
}

page 70052 "LT MCG Part A"
{
    PageType = ListPart;
    SourceTable = "LT MCG Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Note('A.o');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Hit('A', 'q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('A', 'c');
    end;

    var
        Cfg: Codeunit "LT MCG Err Cfg";
}

page 70053 "LT MCG Part B"
{
    PageType = ListPart;
    SourceTable = "LT MCG Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Note('B.o');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Cfg.Hit('B', 'q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('B', 'c');
    end;

    var
        Cfg: Codeunit "LT MCG Err Cfg";
}

codeunit 70134 "LT MCG Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"LT MCG Host", 'OnQueryClosePageEvent', '', false, false)]
    local procedure SHQ(var Rec: Record "LT MCG Row"; var AllowClose: Boolean)
    var
        Cfg: Codeunit "LT MCG Err Cfg";
    begin
        Cfg.Hit('SH', 'q');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCG Host", 'OnClosePageEvent', '', false, false)]
    local procedure SHC(var Rec: Record "LT MCG Row")
    var
        Cfg: Codeunit "LT MCG Err Cfg";
    begin
        Cfg.Hit('SH', 'c');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCG Part A", 'OnQueryClosePageEvent', '', false, false)]
    local procedure SAQ(var Rec: Record "LT MCG Row"; var AllowClose: Boolean)
    var
        Cfg: Codeunit "LT MCG Err Cfg";
    begin
        Cfg.Hit('SA', 'q');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCG Part A", 'OnClosePageEvent', '', false, false)]
    local procedure SAC(var Rec: Record "LT MCG Row")
    var
        Cfg: Codeunit "LT MCG Err Cfg";
    begin
        Cfg.Hit('SA', 'c');
    end;
}

page 70054 "LT MCG Plain"
{
    PageType = Card;
    SourceTable = "LT MCG Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Note('open[' + Rec.GetFilter("No.") + ']' + Rec."No.");
        if Cfg.Closes('EO') then
            Error('boomO');
    end;

    var
        Cfg: Codeunit "LT MCG Scope Cfg";
        G: Integer;

    procedure SetG(N: Integer)
    begin
        G := N;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

// The codeunits stand last: check-singleinstance-fixture-owners.py counts what follows a codeunit, up to the next one, as its own.
codeunit 70135 "LT MCG Counter"
{
    var
        V: Text;

    procedure Add(Tag: Text)
    begin
        V += Tag;
    end;

    procedure Get(): Text
    begin
        exit(V);
    end;
}

codeunit 70136 "LT MCG Cfg"
{
    SingleInstance = true;

    var
        Owner: Text;
        Where: Text;
        Close: Text;
        Site: Text;
        Kind: Text;
        Phase: Text;
        Lines: Text;
        HandlerOk: Boolean;

    procedure Globals(NewOwner: Text; NewWhere: Text; NewClose: Text; Ok: Boolean)
    begin
        Owner := NewOwner;
        Where := NewWhere;
        Close := NewClose;
        Site := '';
        HandlerOk := Ok;
        Lines := '';
    end;

    procedure Errors(NewSite: Text; NewKind: Text; NewPhase: Text)
    begin
        Owner := '';
        Site := NewSite;
        Kind := NewKind;
        Phase := NewPhase;
        HandlerOk := false;
        Lines := '';
    end;

    procedure Again()
    begin
        Site := '';
        HandlerOk := true;
        Lines := '';
    end;

    procedure Ok(): Boolean
    begin
        exit(HandlerOk);
    end;

    procedure IsOwner(O: Text): Boolean
    begin
        exit(Owner = O);
    end;

    procedure Changes(P: Text): Boolean
    begin
        exit((Where = P) or (Where = 'B'));
    end;

    procedure Closes(C: Text): Boolean
    begin
        exit(Close = C);
    end;

    procedure Note(S: Text)
    begin
        if Lines <> '' then
            Lines += ',';
        Lines += S;
    end;

    procedure Trace(): Text
    begin
        exit(Lines);
    end;

    // Logs the slot; raises the configured error when the slot is the configured site and phase.
    procedure Hit(Slot: Text; Ph: Text)
    var
        R: Record "LT MCG Row";
    begin
        Note(Slot + '.' + Ph);
        if (Slot <> Site) or (Ph <> Phase) then
            exit;
        case Kind of
            'Error':
                Error('boom');
            'Empty':
                Error('');
            'TestField':
                R.TestField(Name);
            'FieldError':
                R.FieldError(Name);
            'Get':
                R.Get('NOPE');
            'Insert':
                begin
                    R."No." := '1';
                    R.Insert();
                    Note('past');
                end;
            'Modify':
                begin
                    R."No." := 'NOPE';
                    R.Modify();
                    Note('past');
                end;
            'Confirm':
                if Confirm('Sure?') then;
        end;
    end;
}

codeunit 70137 "LT MCG Err Cfg"
{
    SingleInstance = true;

    var
        Owner: Text;
        Where: Text;
        Close: Text;
        Site: Text;
        Kind: Text;
        Phase: Text;
        Lines: Text;
        HandlerOk: Boolean;

    procedure Globals(NewOwner: Text; NewWhere: Text; NewClose: Text; Ok: Boolean)
    begin
        Owner := NewOwner;
        Where := NewWhere;
        Close := NewClose;
        Site := '';
        HandlerOk := Ok;
        Lines := '';
    end;

    procedure Errors(NewSite: Text; NewKind: Text; NewPhase: Text)
    begin
        Owner := '';
        Site := NewSite;
        Kind := NewKind;
        Phase := NewPhase;
        HandlerOk := false;
        Lines := '';
    end;

    procedure Again()
    begin
        Site := '';
        HandlerOk := true;
        Lines := '';
    end;

    procedure Ok(): Boolean
    begin
        exit(HandlerOk);
    end;

    procedure IsOwner(O: Text): Boolean
    begin
        exit(Owner = O);
    end;

    procedure Changes(P: Text): Boolean
    begin
        exit((Where = P) or (Where = 'B'));
    end;

    procedure Closes(C: Text): Boolean
    begin
        exit(Close = C);
    end;

    procedure Note(S: Text)
    begin
        if Lines <> '' then
            Lines += ',';
        Lines += S;
    end;

    procedure Trace(): Text
    begin
        exit(Lines);
    end;

    // Logs the slot; raises the configured error when the slot is the configured site and phase.
    procedure Hit(Slot: Text; Ph: Text)
    var
        R: Record "LT MCG Row";
    begin
        Note(Slot + '.' + Ph);
        if (Slot <> Site) or (Ph <> Phase) then
            exit;
        case Kind of
            'Error':
                Error('boom');
            'Empty':
                Error('');
            'TestField':
                R.TestField(Name);
            'FieldError':
                R.FieldError(Name);
            'Get':
                R.Get('NOPE');
            'Insert':
                begin
                    R."No." := '1';
                    R.Insert();
                    Note('past');
                end;
            'Modify':
                begin
                    R."No." := 'NOPE';
                    R.Modify();
                    Note('past');
                end;
            'Confirm':
                if Confirm('Sure?') then;
        end;
    end;
}

codeunit 70138 "LT MCG Scope Cfg"
{
    SingleInstance = true;

    var
        Owner: Text;
        Where: Text;
        Close: Text;
        Site: Text;
        Kind: Text;
        Phase: Text;
        Lines: Text;
        HandlerOk: Boolean;

    procedure Globals(NewOwner: Text; NewWhere: Text; NewClose: Text; Ok: Boolean)
    begin
        Owner := NewOwner;
        Where := NewWhere;
        Close := NewClose;
        Site := '';
        HandlerOk := Ok;
        Lines := '';
    end;

    procedure Errors(NewSite: Text; NewKind: Text; NewPhase: Text)
    begin
        Owner := '';
        Site := NewSite;
        Kind := NewKind;
        Phase := NewPhase;
        HandlerOk := false;
        Lines := '';
    end;

    procedure Again()
    begin
        Site := '';
        HandlerOk := true;
        Lines := '';
    end;

    procedure Ok(): Boolean
    begin
        exit(HandlerOk);
    end;

    procedure IsOwner(O: Text): Boolean
    begin
        exit(Owner = O);
    end;

    procedure Changes(P: Text): Boolean
    begin
        exit((Where = P) or (Where = 'B'));
    end;

    procedure Closes(C: Text): Boolean
    begin
        exit(Close = C);
    end;

    procedure Note(S: Text)
    begin
        if Lines <> '' then
            Lines += ',';
        Lines += S;
    end;

    procedure Trace(): Text
    begin
        exit(Lines);
    end;

    // Logs the slot; raises the configured error when the slot is the configured site and phase.
    procedure Hit(Slot: Text; Ph: Text)
    var
        R: Record "LT MCG Row";
    begin
        Note(Slot + '.' + Ph);
        if (Slot <> Site) or (Ph <> Phase) then
            exit;
        case Kind of
            'Error':
                Error('boom');
            'Empty':
                Error('');
            'TestField':
                R.TestField(Name);
            'FieldError':
                R.FieldError(Name);
            'Get':
                R.Get('NOPE');
            'Insert':
                begin
                    R."No." := '1';
                    R.Insert();
                    Note('past');
                end;
            'Modify':
                begin
                    R."No." := 'NOPE';
                    R.Modify();
                    Note('past');
                end;
            'Confirm':
                if Confirm('Sure?') then;
        end;
    end;
}
