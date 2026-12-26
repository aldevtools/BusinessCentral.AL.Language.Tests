// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: none
// What a TestPage does with a value typed into a list part that a Visible expression hid as the page opened: a second part
// over the same table, a save that is refused, other close actions, open routes and page types, a second write, host moves.
// LT PHM Ctl records the triggers in order; a step is written as "|name" after its triggers, with the error and, when they
// changed, the rows that differ from the setup.
codeunit 68030 "LT PHM Ctl"
{
    SingleInstance = true;
    var T: TextBuilder; Flags: Text; Prev: Text; Last: Text;
    procedure Reset(NewFlags: Text) begin Clear(T); Flags := NewFlags; Prev := ''; Last := ''; end;
    procedure Has(F: Text): Boolean begin exit(StrPos(Flags, F) > 0); end;
    procedure Log(S: Text) begin if (S <> Last) and not IsRead(S) then T.Append(S + ';'); Last := S; end;
    // Record reads and the trace of the open are left out: they are not what these cases are about.
    local procedure IsRead(S: Text): Boolean
    begin
        exit((S in ['HO', 'tv', '2.NR']) or S.StartsWith('g(') or S.StartsWith('2.g(') or S.StartsWith('C('));
    end;

    procedure Get(): Text begin exit(T.ToText()); end;
    local procedure Add(var S: Text; Head: Code[20]; No: Integer; Note: Text; Base: Text)
    var L: Record "LT PHM Line";
    begin
        if Note <> Base then S += Head + '/' + Format(No, 0, 9) + '=' + Note + ',';
    end;
    // Only what differs from the rows of the setup.
    procedure Rows(): Text
    var L: Record "LT PHM Line"; H: Record "LT PHM Head"; S: Text; B: Text;
    begin
        if L.FindSet() then repeat
            B := '';
            if (L."Head Code" = 'H1') and (L."Line No." = 10000) then B := 'old';
            if (L."Head Code" = 'H1') and (L."Line No." = 20000) then B := 'old2';
            if (L."Head Code" = 'H2') and (L."Line No." = 10000) then B := 'h2old';
            if (L."Head Code" = 'A0') then B := 'a0old';
            if (B = '') or (L.Note <> B) then S += L."Head Code" + '/' + Format(L."Line No.", 0, 9) + '=' + L.Note + ',';
        until L.Next() = 0;
        if H.FindSet() then repeat if not (H."Code" in ['H1', 'H2']) then S += 'head ' + H."Code" + ','; until H.Next() = 0;
        exit('(' + S + ')');
    end;
    procedure After(Step: Text)
    var E: Text; R: Text;
    begin
        E := GetLastErrorText();
        if E <> 'ran' then E := '!' + E + '{' + GetLastErrorCode() + '}' else E := '';
        // The text of this error holds a number that depends on the object ids, so only the code is kept.
        if GetLastErrorCode() = 'TestActionNotFound' then
            if E.StartsWith('!The action with ID') then
                E := '!{TestActionNotFound}';
        if Step = 'open' then begin
            Clear(T); Last := '';
            if E <> '' then Log('open' + E);
            Prev := Rows();
        end else begin
            R := Rows();
            if R = Prev then R := '' else Prev := R;
            Last := '';
            Log('|' + Step + E + R);
        end;
        ClearLastError();
    end;
}
table 68000 "LT PHM Head"
{
    fields { field(1; "Code"; Code[20]) { } field(2; Name; Text[50]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}
table 68001 "LT PHM Line"
{
    fields
    {
        field(1; "Head Code"; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Note; Text[50]) { trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('tv'); end; }
        field(4; Extra; Text[10]) { }
    }
    keys { key(PK; "Head Code", "Line No.") { Clustered = true; } }
    trigger OnInsert() var C: Codeunit "LT PHM Ctl"; begin C.Log('TI'); if C.Has('terrins') then Error('TABLE INSERT ERR'); end;
    trigger OnModify() var C: Codeunit "LT PHM Ctl"; begin C.Log('TM'); if C.Has('terrmod') then Error('TABLE MODIFY ERR'); end;
}
table 68002 "LT PHM Other"
{
    fields { field(1; "Head Code"; Code[20]) { } field(3; Note; Text[50]) { } }
    keys { key(PK; "Head Code") { Clustered = true; } }
}
page 68030 "LT PHM Lines"
{
    PageType = ListPart;
    SourceTable = "LT PHM Line";
    AutoSplitKey = true; 
    layout { area(Content) { repeater(Rows) { field(NoteCtl; Rec.Note) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('V'); if C.Has('testfield') then Rec.TestField(Extra); end; } } } }
    trigger OnNewRecord(Below: Boolean) var C: Codeunit "LT PHM Ctl"; begin C.Log('NR'); end;
    trigger OnInsertRecord(Below: Boolean): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('IR'); exit(not C.Has('insfalse')); end;
    trigger OnModifyRecord(): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('MR'); exit(not C.Has('modfalse')); end;
    trigger OnAfterGetRecord() var C: Codeunit "LT PHM Ctl"; begin if '' <> '' then C.Log('g(' + Rec.Note + ')'); end;
}
page 68031 "LT PHM Lines NoMod"
{
    PageType = ListPart;
    SourceTable = "LT PHM Line";
    AutoSplitKey = true; ModifyAllowed = false;
    layout { area(Content) { repeater(Rows) { field(NoteCtl; Rec.Note) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('V'); if C.Has('testfield') then Rec.TestField(Extra); end; } } } }
    trigger OnNewRecord(Below: Boolean) var C: Codeunit "LT PHM Ctl"; begin C.Log('NR'); end;
    trigger OnInsertRecord(Below: Boolean): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('IR'); exit(not C.Has('insfalse')); end;
    trigger OnModifyRecord(): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('MR'); exit(not C.Has('modfalse')); end;
    trigger OnAfterGetRecord() var C: Codeunit "LT PHM Ctl"; begin if '' <> '' then C.Log('g(' + Rec.Note + ')'); end;
}
page 68032 "LT PHM Lines NoIns"
{
    PageType = ListPart;
    SourceTable = "LT PHM Line";
    AutoSplitKey = true; InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field(NoteCtl; Rec.Note) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('V'); if C.Has('testfield') then Rec.TestField(Extra); end; } } } }
    trigger OnNewRecord(Below: Boolean) var C: Codeunit "LT PHM Ctl"; begin C.Log('NR'); end;
    trigger OnInsertRecord(Below: Boolean): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('IR'); exit(not C.Has('insfalse')); end;
    trigger OnModifyRecord(): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('MR'); exit(not C.Has('modfalse')); end;
    trigger OnAfterGetRecord() var C: Codeunit "LT PHM Ctl"; begin if '' <> '' then C.Log('g(' + Rec.Note + ')'); end;
}
page 68033 "LT PHM Second"
{
    PageType = ListPart;
    SourceTable = "LT PHM Line";
    AutoSplitKey = true; 
    layout { area(Content) { repeater(Rows) { field(NoteCtl; Rec.Note) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('2.V'); if C.Has('testfield') then Rec.TestField(Extra); end; } } } }
    trigger OnNewRecord(Below: Boolean) var C: Codeunit "LT PHM Ctl"; begin C.Log('2.NR'); end;
    trigger OnInsertRecord(Below: Boolean): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('2.IR'); exit(not C.Has('insfalse')); end;
    trigger OnModifyRecord(): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('2.MR'); exit(not C.Has('modfalse')); end;
    trigger OnAfterGetRecord() var C: Codeunit "LT PHM Ctl"; begin if '2.' <> '' then C.Log('g(' + Rec.Note + ')'); end;
}
page 68034 "LT PHM Second Card"
{
    PageType = CardPart;
    SourceTable = "LT PHM Line";
     
    layout { area(Content) { field(NoteCtl; Rec.Note) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('2.V'); if C.Has('testfield') then Rec.TestField(Extra); end; } } }
    trigger OnNewRecord(Below: Boolean) var C: Codeunit "LT PHM Ctl"; begin C.Log('2.NR'); end;
    trigger OnInsertRecord(Below: Boolean): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('2.IR'); exit(not C.Has('insfalse')); end;
    trigger OnModifyRecord(): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('2.MR'); exit(not C.Has('modfalse')); end;
    trigger OnAfterGetRecord() var C: Codeunit "LT PHM Ctl"; begin if '2.' <> '' then C.Log('g(' + Rec.Note + ')'); end;
}
page 68035 "LT PHM Others"
{
    PageType = ListPart;
    SourceTable = "LT PHM Other";
     
    layout { area(Content) { repeater(Rows) { field(NoteCtl; Rec.Note) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('2.V');  end; } } } }
    trigger OnNewRecord(Below: Boolean) var C: Codeunit "LT PHM Ctl"; begin C.Log('2.NR'); end;
    trigger OnInsertRecord(Below: Boolean): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('2.IR'); exit(not C.Has('insfalse')); end;
    trigger OnModifyRecord(): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('2.MR'); exit(not C.Has('modfalse')); end;
    trigger OnAfterGetRecord() var C: Codeunit "LT PHM Ctl"; begin if '2.' <> '' then C.Log('g(' + Rec.Note + ')'); end;
}
page 68036 "LT PHM Card"
{
    PageType = Card;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68037 "LT PHM Card NoMod"
{
    PageType = Card;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines NoMod") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68038 "LT PHM Card NoIns"
{
    PageType = Card;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines NoIns") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68039 "LT PHM Doc SecLinked"
{
    PageType = Document;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Second") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68040 "LT PHM Doc SecFree"
{
    PageType = Document;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Second") { ApplicationArea = All;   } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68041 "LT PHM Doc SecCard"
{
    PageType = Document;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Second Card") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68042 "LT PHM Doc SecHidden"
{
    PageType = Document;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Second") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68043 "LT PHM Doc"
{
    PageType = Document;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68044 "LT PHM Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT PHM Head";
    layout { area(Content) { repeater(Rows) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68045 "LT PHM List"
{
    PageType = List;
    SourceTable = "LT PHM Head";
    layout { area(Content) { repeater(Rows) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68046 "LT PHM Dialog"
{
    PageType = StandardDialog;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68047 "LT PHM Navigate"
{
    PageType = NavigatePage;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code"); Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
page 68048 "LT PHM Card NoLink"
{
    PageType = Card;
    SourceTable = "LT PHM Head";
    layout { area(Content) { group(General) { field(CodeCtl; Rec."Code") { ApplicationArea = All; }
        field(Poke; Poke) { ApplicationArea = All; trigger OnValidate() var C: Codeunit "LT PHM Ctl"; begin C.Log('HV' + C.Rows()); end; } } part(Lines; "LT PHM Lines") { ApplicationArea = All;  Visible = ShowLines; } part(Second; "LT PHM Others") { ApplicationArea = All; SubPageLink = "Head Code" = field("Code");  } } }
    actions { area(Processing) { action(Look) { ApplicationArea = All; trigger OnAction() var C: Codeunit "LT PHM Ctl"; begin C.Log('HA' + C.Rows()); end; } } }
    trigger OnOpenPage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HO'); end;
    trigger OnAfterGetCurrRecord() var C: Codeunit "LT PHM Ctl"; begin C.Log('C(' + Rec."Code" + ')'); end;
    trigger OnQueryClosePage(A: Action): Boolean var C: Codeunit "LT PHM Ctl"; begin C.Log('QC(' + Format(A) + ')'); exit(true); end;
    trigger OnClosePage() var C: Codeunit "LT PHM Ctl"; begin C.Log('HC'); end;
    var ShowLines: Boolean; Poke: Text[10];
}
