// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): RunPageMode = Create onto a Card and a List with a part.
// Cells <page><start>_<step>: C = Card, V = Card with SourceTableView, L = List, W = List with SourceTableView; L = the link field has a
//   start value from OnNewRecord, P = it has none. O = read the shown values and close, U = type a value first.
// Measured on 28.5: Card and List show the start value's rows, or the blank line when there is none, the same with a SourceTableView.
// Not measured: RunModal, temporary table, two link fields.

table 65335 "PB5 Host"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 65336 "PB5 Doc"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Sell-to No."; Code[10]) { }
        field(3; Memo; Text[30]) { }
        field(4; Kind; Option) { OptionMembers = A,B; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 65337 "PB5 Line"
{
    fields
    {
        field(1; CK; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Txt; Text[30]) { }
    }
    keys { key(PK; CK, "Line No.") { Clustered = true; } }
}

codeunit 65335 "PB5 Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;
        StartSet: Boolean;

    procedure Reset(NewStartSet: Boolean)
    begin
        Entries.Clear();
        StartSet := NewStartSet;
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append(' | ');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Doc(Step: Text; var Rec: Record "PB5 Doc")
    begin
        if (Step = 'new') and StartSet then
            Rec."Sell-to No." := 'H1';
        Add(StrSubstNo('%1 [%2,%3,%4,%5]', Step, Rec."No.", Rec."Sell-to No.", Rec.Memo, Rec.Kind));
    end;

    procedure Rows()
    var
        D: Record "PB5 Doc";
    begin
        if D.FindSet() then
            repeat
                Doc('docrow', D);
            until D.Next() = 0;
    end;
}

page 65335 "PB5 Lines"
{
    PageType = ListPart;
    SourceTable = "PB5 Line";

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord() begin Log.Add('l.get ' + Rec.Txt); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('l.cur ' + Rec.Txt); end;

    var
        Log: Codeunit "PB5 Log";
}

page 65336 "PB5 Card"
{
    PageType = Card;
    SourceTable = "PB5 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            part(Lines; "PB5 Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB5 Log";
}

page 65337 "PB5 CardV"
{
    PageType = Card;
    SourceTable = "PB5 Doc";
    SourceTableView = where(Kind = const(A));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            part(Lines; "PB5 Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB5 Log";
}

page 65338 "PB5 List"
{
    PageType = List;
    SourceTable = "PB5 Doc";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PB5 Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB5 Log";
}

page 65339 "PB5 ListV"
{
    PageType = List;
    SourceTable = "PB5 Doc";
    SourceTableView = where(Kind = const(A));

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PB5 Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB5 Log";
}

page 65340 "PB5 H"
{
    PageType = Card;
    SourceTable = "PB5 Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(CL) { ApplicationArea = All; RunObject = page "PB5 Card"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(CP) { ApplicationArea = All; RunObject = page "PB5 Card"; RunPageMode = Create; }
            action(VL) { ApplicationArea = All; RunObject = page "PB5 CardV"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(VP) { ApplicationArea = All; RunObject = page "PB5 CardV"; RunPageMode = Create; }
            action(LL) { ApplicationArea = All; RunObject = page "PB5 List"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(LP) { ApplicationArea = All; RunObject = page "PB5 List"; RunPageMode = Create; }
            action(WL) { ApplicationArea = All; RunObject = page "PB5 ListV"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(WP) { ApplicationArea = All; RunObject = page "PB5 ListV"; RunPageMode = Create; }
        }
    }
}

// Cell: C Card, V Card with SourceTableView, L List, W List with SourceTableView; L = with RunPageLink (set start value), P = without.
codeunit 65336 "RPM Create Card List"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PB5 Log";

    local procedure Seed()
    var
        H: Record "PB5 Host";
        D: Record "PB5 Doc";
        L: Record "PB5 Line";
    begin
        H.DeleteAll();
        D.DeleteAll();
        L.DeleteAll();
        H."No." := 'H1';
        H.Insert();
        D."No." := 'D1';
        D."Sell-to No." := 'H1';
        D.Memo := 'existing';
        D.Insert();
        L."Line No." := 10000;
        L.Txt := 'blank-line';
        L.Insert();
        L.CK := 'H1';
        L.Txt := 'h1-line';
        L.Insert();
    end;

    local procedure Go(Opening: Text; Op: Text)
    var
        C: TestPage "PB5 Card";
        V: TestPage "PB5 CardV";
        L: TestPage "PB5 List";
        W: TestPage "PB5 ListV";
        H: TestPage "PB5 H";
    begin
        Log.Reset(CopyStr(Opening, 2, 1) = 'L');
        Seed();
        asserterror begin
            H.OpenEdit();
            case CopyStr(Opening, 1, 1) of
                'C':
                    begin
                        C.Trap();
                        if Opening = 'CL' then H.CL.Invoke() else H.CP.Invoke();
                        Log.Add('OPENED');
                        Log.Add(StrSubstNo('shown no=%1 memo=%2 lines=%3', C."No.".Value, C.Memo.Value, C.Lines.Txt.Value));
                        if Op = 'U' then begin
                            C.Memo.SetValue('m');
                            Log.Add('SET');
                            Log.Add(StrSubstNo('shown no=%1 memo=%2 lines=%3', C."No.".Value, C.Memo.Value, C.Lines.Txt.Value));
                        end;
                        C.Close();
                    end;
                'V':
                    begin
                        V.Trap();
                        if Opening = 'VL' then H.VL.Invoke() else H.VP.Invoke();
                        Log.Add('OPENED');
                        Log.Add(StrSubstNo('shown no=%1 memo=%2 lines=%3', V."No.".Value, V.Memo.Value, V.Lines.Txt.Value));
                        if Op = 'U' then begin
                            V.Memo.SetValue('m');
                            Log.Add('SET');
                            Log.Add(StrSubstNo('shown no=%1 memo=%2 lines=%3', V."No.".Value, V.Memo.Value, V.Lines.Txt.Value));
                        end;
                        V.Close();
                    end;
                'L':
                    begin
                        L.Trap();
                        if Opening = 'LL' then H.LL.Invoke() else H.LP.Invoke();
                        Log.Add('OPENED');
                        Log.Add(StrSubstNo('shown no=%1 memo=%2 lines=%3', L."No.".Value, L.Memo.Value, L.Lines.Txt.Value));
                        if Op = 'U' then begin
                            L.Memo.SetValue('m');
                            Log.Add('SET');
                            Log.Add(StrSubstNo('shown no=%1 memo=%2 lines=%3', L."No.".Value, L.Memo.Value, L.Lines.Txt.Value));
                        end;
                        L.Close();
                    end;
                'W':
                    begin
                        W.Trap();
                        if Opening = 'WL' then H.WL.Invoke() else H.WP.Invoke();
                        Log.Add('OPENED');
                        Log.Add(StrSubstNo('shown no=%1 memo=%2 lines=%3', W."No.".Value, W.Memo.Value, W.Lines.Txt.Value));
                        if Op = 'U' then begin
                            W.Memo.SetValue('m');
                            Log.Add('SET');
                            Log.Add(StrSubstNo('shown no=%1 memo=%2 lines=%3', W."No.".Value, W.Memo.Value, W.Lines.Txt.Value));
                        end;
                        W.Close();
                    end;
            end;
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected(Opening, Op), Log.Get(), Opening + '_' + Op);
    end;

    var
        Assert: Codeunit Assert;
        StartValueL: Label 'new [,H1,,A] | cur [,H1,,A] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ', Locked = true;
        NoValueL: Label 'new [,,,A] | cur [,,,A] | l.get blank-line | l.get blank-line | l.cur blank-line | OPENED | ', Locked = true;
        InsH1L: Label 'ins [,H1,,A] | ', Locked = true;
        InsBlankL: Label 'ins [,,,A] | ', Locked = true;
        BlankReadL: Label 'l.get blank-line | l.get blank-line | l.cur blank-line | ', Locked = true;
        ExistingL: Label 'docrow [D1,H1,existing,A] | END=PBSTOP | ', Locked = true;

    local procedure Expected(Opening: Text; Op: Text): Text
    var
        IsCard: Boolean;
        HasValue: Boolean;
    begin
        IsCard := CopyStr(Opening, 1, 1) in ['C', 'V'];
        HasValue := CopyStr(Opening, 2, 1) = 'L';
        if HasValue then begin
            if IsCard then begin
                if Op = 'O' then
                    exit(StartValueL + InsH1L + 'shown no= memo= lines=h1-line | docrow [,H1,,A] | ' + ExistingL);
                exit(StartValueL + InsH1L + 'shown no= memo= lines=h1-line | SET | shown no= memo=m lines=h1-line | mod [,H1,m,A] | docrow [,H1,m,A] | ' + ExistingL);
            end;
            if Op = 'O' then
                exit(StartValueL + 'shown no= memo= lines=h1-line | ' + ExistingL);
            exit(StartValueL + 'shown no= memo= lines=h1-line | ' + InsH1L + 'SET | shown no= memo=m lines=h1-line | mod [,H1,m,A] | docrow [,H1,m,A] | ' + ExistingL);
        end;
        if IsCard then begin
            if Op = 'O' then
                exit(NoValueL + InsBlankL + BlankReadL + 'shown no= memo= lines=blank-line | docrow [,,,A] | ' + ExistingL);
            exit(NoValueL + InsBlankL + BlankReadL + 'shown no= memo= lines=blank-line | ' + BlankReadL +
                'SET | shown no= memo=m lines=blank-line | mod [,,m,A] | docrow [,,m,A] | ' + ExistingL);
        end;
        if Op = 'O' then
            exit(NoValueL + 'shown no= memo= lines=blank-line | ' + ExistingL);
        exit(NoValueL + 'shown no= memo= lines=blank-line | ' + InsBlankL + BlankReadL + BlankReadL +
            'SET | shown no= memo=m lines=blank-line | mod [,,m,A] | docrow [,,m,A] | ' + ExistingL);
    end;

    [Test]
    procedure CL_O() begin Go('CL', 'O'); end;
    [Test]
    procedure CL_U() begin Go('CL', 'U'); end;
    [Test]
    procedure CP_O() begin Go('CP', 'O'); end;
    [Test]
    procedure CP_U() begin Go('CP', 'U'); end;
    [Test]
    procedure VL_O() begin Go('VL', 'O'); end;
    [Test]
    procedure VL_U() begin Go('VL', 'U'); end;
    [Test]
    procedure VP_O() begin Go('VP', 'O'); end;
    [Test]
    procedure VP_U() begin Go('VP', 'U'); end;
    [Test]
    procedure LL_O() begin Go('LL', 'O'); end;
    [Test]
    procedure LL_U() begin Go('LL', 'U'); end;
    [Test]
    procedure LP_O() begin Go('LP', 'O'); end;
    [Test]
    procedure LP_U() begin Go('LP', 'U'); end;
    [Test]
    procedure WL_O() begin Go('WL', 'O'); end;
    [Test]
    procedure WL_U() begin Go('WL', 'U'); end;
    [Test]
    procedure WP_O() begin Go('WP', 'O'); end;
    [Test]
    procedure WP_U() begin Go('WP', 'U'); end;
}
