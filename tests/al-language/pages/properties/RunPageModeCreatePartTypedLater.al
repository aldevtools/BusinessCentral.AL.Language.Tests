// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, pages, page extensions, subscribers and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a value typed into a part, or into the header, of a page opened with RunPageMode Create, and the calls that
//   follow it. Each test asserts the whole log of triggers, part rows read, call results and stored rows.
// Cells: O = header with Memo before Sell; U = Sell typed, then a part call; T = typed part reads (0 = first call, V = after Value);
//   S = a second part call after Value; P = Previous or a filter as the first call; H = Memo or Sell typed, then a part call;
//   X = a raise on SetValue of Sell (X page extension, T table subscriber, P page subscriber; N = page without a part).
//   D = Document content part, F = Document FactBox, L = List FactBox.
// Stored-line cells (a value set on a stored part line, then a move, Close, an action or a header SetValue): V = after Value;
//   W = after Memo was typed; U_F_SV* = after Sell was typed; X_F, X_L = two moves, and a second call after the move or the action.
//   Y = after Value, Memo or Sell typed, then alone, or followed by a part call, a second part value or the header action HA.
//   Z = Memo or Sell typed without a Value read first (Z_F) or on the page opened by Page.Run with a record (Z_R), then HA.
//   Q = Memo typed on the Document content part page, then HA.
// Measured on 28.5. The cells named O, U, T, S, P, H and X_N, X_X, X_T, X_P ran without the header action HA of the D, F and L pages.
// The PS cells (save in a FactBox part, header action on Page.Run and temporary source tables) are described in
//   RunPageModeCreatePartSave.al.
// Not measured: CardPart, a temporary table in the other cells, RunModal, New followed by typing on a part line.

table 94429 "RPM PT Host"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94430 "RPM PT Doc"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Sell-to No."; Code[10]) { }
        field(3; Memo; Text[30]) { }
        field(4; Kind; Option) { OptionMembers = Quote,Order; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94431 "RPM PT Line"
{
    fields
    {
        field(1; CK; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Txt; Text[30]) { }
        field(4; Int; Integer) { }
        field(5; Dec; Decimal) { }
        field(6; Boo; Boolean) { }
        field(7; Dat; Date) { }
        field(8; Dtm; DateTime) { }
        field(9; Tim; Time) { }
    }
    keys { key(PK; CK, "Line No.") { Clustered = true; } }
}

codeunit 94429 "RPM PT Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        Entries.Clear();
        Mode := NewMode;
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append('|');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Doc(Step: Text; var Rec: Record "RPM PT Doc")
    begin
        Add(StrSubstNo('%1[%2,%3,%4]', Step, Rec."No.", Rec."Sell-to No.", Rec.Memo));
    end;

    procedure Raise(Source: Text)
    begin
        if Mode <> Source then
            exit;
        Add('raise ' + Source);
        Error('PT boom %1', Source);
    end;

    procedure Rows()
    var
        D: Record "RPM PT Doc";
        L: Record "RPM PT Line";
    begin
        if D.FindSet() then
            repeat
                Doc('row', D);
            until D.Next() = 0;
        if L.FindSet() then
            repeat
                Add(L.Txt);
            until L.Next() = 0;
    end;
}

codeunit 94431 "RPM PT Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"RPM PT Doc", 'OnAfterValidateEvent', 'Sell-to No.', false, false)]
    local procedure OnTable(var Rec: Record "RPM PT Doc"; var xRec: Record "RPM PT Doc"; CurrFieldNo: Integer)
    var
        Log: Codeunit "RPM PT Log";
    begin
        Log.Raise('T');
    end;

    [EventSubscriber(ObjectType::Page, Page::"RPM PT N", 'OnAfterValidateEvent', 'Sell', false, false)]
    local procedure OnPageN(var Rec: Record "RPM PT Doc"; var xRec: Record "RPM PT Doc")
    var
        Log: Codeunit "RPM PT Log";
    begin
        Log.Raise('P');
    end;

    [EventSubscriber(ObjectType::Page, Page::"RPM PT E", 'OnAfterValidateEvent', 'Sell', false, false)]
    local procedure OnPage(var Rec: Record "RPM PT Doc"; var xRec: Record "RPM PT Doc")
    var
        Log: Codeunit "RPM PT Log";
    begin
        Log.Raise('P');
    end;
}

page 94497 "RPM PT Lines"
{
    PageType = ListPart;
    SourceTable = "RPM PT Line";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(LNo; Rec."Line No.") { ApplicationArea = All; }
                field(Int; Rec.Int) { ApplicationArea = All; }
                field(Dec; Rec.Dec) { ApplicationArea = All; }
                field(Boo; Rec.Boo) { ApplicationArea = All; }
                field(Dat; Rec.Dat) { ApplicationArea = All; }
                field(Dtm; Rec.Dtm) { ApplicationArea = All; }
                field(Tim; Rec.Tim) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Rec.Txt);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('l.new ' + Rec.CK); end;
    trigger OnAfterGetRecord() begin Log.Add('g ' + Rec.Txt); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('c ' + Rec.Txt); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('l.ins ' + Rec.CK); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('l.mod ' + Rec.Txt); exit(true); end;

    var
        Log: Codeunit "RPM PT Log";
}

page 94499 "RPM PT D"
{
    PageType = Document;
    SourceTable = "RPM PT Doc";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
            }
            part(Lines; "RPM PT Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(HA) { ApplicationArea = All; trigger OnAction() begin Log.Doc('hact', Rec); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Sell-to No." := 'H1';
        Log.Doc('new', Rec);
    end;

    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PT Log";
}

page 94500 "RPM PT F"
{
    PageType = Document;
    SourceTable = "RPM PT Doc";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "RPM PT Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HA) { ApplicationArea = All; trigger OnAction() begin Log.Doc('hact', Rec); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Sell-to No." := 'H1';
        Log.Doc('new', Rec);
    end;

    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PT Log";
}

page 94501 "RPM PT L"
{
    PageType = List;
    SourceTable = "RPM PT Doc";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "RPM PT Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HA) { ApplicationArea = All; trigger OnAction() begin Log.Doc('hact', Rec); end; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Sell-to No." := 'H1';
        Log.Doc('new', Rec);
    end;

    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PT Log";
}

page 94503 "RPM PT E"
{
    PageType = Card;
    SourceTable = "RPM PT Doc";
    SourceTableView = where(Kind = filter(Order));

    layout
    {
        area(Content)
        {
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            part(Lines; "RPM PT Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PT Log";
}

pageextension 94429 "RPM PT E Ext" extends "RPM PT E"
{
    layout
    {
        modify(Sell)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "RPM PT Log";
            begin
                Log.Raise('X');
            end;
        }
    }
}

page 94502 "RPM PT H"
{
    PageType = Card;
    SourceTable = "RPM PT Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(AD) { ApplicationArea = All; RunObject = page "RPM PT D"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AF) { ApplicationArea = All; RunObject = page "RPM PT F"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AL) { ApplicationArea = All; RunObject = page "RPM PT L"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AE) { ApplicationArea = All; RunObject = page "RPM PT E"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AN) { ApplicationArea = All; RunObject = page "RPM PT N"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(ADM) { ApplicationArea = All; RunObject = page "RPM PT DM"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AFM) { ApplicationArea = All; RunObject = page "RPM PT FM"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

// As "RPM PT D" and "RPM PT F", with Memo before Sell.
page 94505 "RPM PT DM"
{
    PageType = Document;
    SourceTable = "RPM PT Doc";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            }
            part(Lines; "RPM PT Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Sell-to No." := 'H1';
        Log.Doc('new', Rec);
    end;

    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PT Log";
}

page 94506 "RPM PT FM"
{
    PageType = Document;
    SourceTable = "RPM PT Doc";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(Memo; Rec.Memo) { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "RPM PT Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Sell-to No." := 'H1';
        Log.Doc('new', Rec);
    end;

    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PT Log";
}

// As "RPM PT E", without a part.
page 94504 "RPM PT N"
{
    PageType = Card;
    SourceTable = "RPM PT Doc";
    SourceTableView = where(Kind = filter(Order));

    layout
    {
        area(Content)
        {
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM PT Log";
}

pageextension 94430 "RPM PT N Ext" extends "RPM PT N"
{
    layout
    {
        modify(Sell)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "RPM PT Log";
            begin
                Log.Raise('X');
            end;
        }
    }
}

codeunit 94432 "RPM Create Part Typed Later"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM PT Log";
        PSLog: Codeunit "RPM PS Log";
        PSLauncher: TestPage "RPM PS Launcher";
        PSRec: Record "RPM PS Doc";
        PSTemp: Record "RPM PS Doc" temporary;

    local procedure Line(CK: Code[10]; LineNo: Integer; Txt: Text[30]; N: Integer)
    var
        L: Record "RPM PT Line";
    begin
        L.CK := CK;
        L."Line No." := LineNo;
        L.Txt := Txt;
        L.Int := N;
        L.Dec := N + 0.5;
        L.Boo := N > 1;
        L.Dat := DMY2Date(N, 1, 2020);
        L.Tim := 010000T + N * 3600000;
        L.Dtm := CreateDateTime(L.Dat, L.Tim);
        L.Insert();
    end;

    local procedure Seed()
    var
        H: Record "RPM PT Host";
        D: Record "RPM PT Doc";
        L: Record "RPM PT Line";
    begin
        H.DeleteAll();
        D.DeleteAll();
        L.DeleteAll();
        H."No." := 'H1';
        H.Insert();
        Line('', 10000, 'b', 1);
        Line('H1', 10000, 'a1', 2);
        Line('H1', 20000, 'a2', 3);
        Line('H2', 10000, 'c', 4);
    end;

    // Every cell: open by the action, then the steps, then a tail that shows which rows the part holds.
    local procedure Go(Host: Text; Steps: Text; Expected: Text)
    var
        H: TestPage "RPM PT H";
        D: TestPage "RPM PT D";
        F: TestPage "RPM PT F";
        L: TestPage "RPM PT L";
        Step: Text;
    begin
        Log.Reset('');
        Seed();
        asserterror begin
            H.OpenEdit();
            case Host of
                'D':
                    begin
                        D.Trap();
                        H.AD.Invoke();
                    end;
                'F':
                    begin
                        F.Trap();
                        H.AF.Invoke();
                    end;
                'L':
                    begin
                        L.Trap();
                        H.AL.Invoke();
                    end;
            end;
            Log.Reset('');
            foreach Step in Steps.Split(' ') do
                case Host of
                    'D':
                        StepD(D, Step);
                    'F':
                        StepF(F, Step);
                    'L':
                        StepL(L, Step);
                end;
            Log.Add('TAIL');
            case Host of
                'D':
                    begin
                        StepD(D, 'VAL');
                        StepD(D, 'FI');
                        StepD(D, 'VAL');
                        D.Close();
                    end;
                'F':
                    begin
                        StepF(F, 'VAL');
                        StepF(F, 'FI');
                        StepF(F, 'VAL');
                        F.Close();
                    end;
                'L':
                    begin
                        StepL(L, 'VAL');
                        StepL(L, 'FI');
                        StepL(L, 'VAL');
                        L.Close();
                    end;
            end;
            H.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PTSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure StepD(var T: TestPage "RPM PT D"; Step: Text)
    begin
        case Step of
            'VAL':
                Log.Add('v=' + T.Lines.Txt.Value);
            'INT':
                Log.Add('int=' + Format(T.Lines.Int.AsInteger(), 0, 9));
            'DEC':
                Log.Add('dec=' + Format(T.Lines.Dec.AsDecimal(), 0, 9));
            'BOO':
                Log.Add('boo=' + Format(T.Lines.Boo.AsBoolean(), 0, 9));
            'DAT':
                Log.Add('dat=' + Format(T.Lines.Dat.AsDate(), 0, 9));
            'DTM':
                Log.Add('dtm=' + Format(T.Lines.Dtm.AsDateTime(), 0, 9));
            'TIM':
                Log.Add('tim=' + Format(T.Lines.Tim.AsTime(), 0, 9));
            'AEQ':
                begin
                    T.Lines.Int.AssertEquals(2);
                    Log.Add('int is 2');
                end;
            'FI':
                Log.Add(StrSubstNo('first=%1', T.Lines.First()));
            'LA':
                Log.Add(StrSubstNo('last=%1', T.Lines.Last()));
            'NX':
                Log.Add(StrSubstNo('next=%1', T.Lines.Next()));
            'PR':
                Log.Add(StrSubstNo('prev=%1', T.Lines.Previous()));
            'GK':
                Log.Add(StrSubstNo('goto=%1', T.Lines.GoToKey('H1', 20000)));
            'FL':
                begin
                    T.Lines.Filter.SetFilter("Line No.", '20000');
                    Log.Add('filtered');
                end;
            'SV':
                begin
                    T.Lines.Txt.SetValue('s');
                    Log.Add('set');
                end;
            'NW':
                begin
                    T.Lines.New();
                    Log.Add('newed');
                end;
            'AC':
                begin
                    T.Lines.Act.Invoke();
                    Log.Add('invoked');
                end;
            'HM':
                begin
                    T.Memo.SetValue('m');
                    Log.Add('typed m');
                end;
            'HS':
                begin
                    T.Sell.SetValue('H2');
                    Log.Add('typed H2');
                end;
        end;
    end;

    local procedure StepF(var T: TestPage "RPM PT F"; Step: Text)
    begin
        case Step of
            'VAL':
                Log.Add('v=' + T.Lines.Txt.Value);
            'INT':
                Log.Add('int=' + Format(T.Lines.Int.AsInteger(), 0, 9));
            'DEC':
                Log.Add('dec=' + Format(T.Lines.Dec.AsDecimal(), 0, 9));
            'BOO':
                Log.Add('boo=' + Format(T.Lines.Boo.AsBoolean(), 0, 9));
            'DAT':
                Log.Add('dat=' + Format(T.Lines.Dat.AsDate(), 0, 9));
            'DTM':
                Log.Add('dtm=' + Format(T.Lines.Dtm.AsDateTime(), 0, 9));
            'TIM':
                Log.Add('tim=' + Format(T.Lines.Tim.AsTime(), 0, 9));
            'AEQ':
                begin
                    T.Lines.Int.AssertEquals(2);
                    Log.Add('int is 2');
                end;
            'FI':
                Log.Add(StrSubstNo('first=%1', T.Lines.First()));
            'LA':
                Log.Add(StrSubstNo('last=%1', T.Lines.Last()));
            'NX':
                Log.Add(StrSubstNo('next=%1', T.Lines.Next()));
            'PR':
                Log.Add(StrSubstNo('prev=%1', T.Lines.Previous()));
            'GK':
                Log.Add(StrSubstNo('goto=%1', T.Lines.GoToKey('H1', 20000)));
            'FL':
                begin
                    T.Lines.Filter.SetFilter("Line No.", '20000');
                    Log.Add('filtered');
                end;
            'SV':
                begin
                    T.Lines.Txt.SetValue('s');
                    Log.Add('set');
                end;
            'NW':
                begin
                    T.Lines.New();
                    Log.Add('newed');
                end;
            'AC':
                begin
                    T.Lines.Act.Invoke();
                    Log.Add('invoked');
                end;
            'HM':
                begin
                    T.Memo.SetValue('m');
                    Log.Add('typed m');
                end;
            'HS':
                begin
                    T.Sell.SetValue('H2');
                    Log.Add('typed H2');
                end;
            'HA':
                begin
                    T.HA.Invoke();
                    Log.Add('hinvoked');
                end;
        end;
    end;

    local procedure StepL(var T: TestPage "RPM PT L"; Step: Text)
    begin
        case Step of
            'VAL':
                Log.Add('v=' + T.Lines.Txt.Value);
            'FI':
                Log.Add(StrSubstNo('first=%1', T.Lines.First()));
            'LA':
                Log.Add(StrSubstNo('last=%1', T.Lines.Last()));
            'NX':
                Log.Add(StrSubstNo('next=%1', T.Lines.Next()));
            'PR':
                Log.Add(StrSubstNo('prev=%1', T.Lines.Previous()));
            'GK':
                Log.Add(StrSubstNo('goto=%1', T.Lines.GoToKey('H1', 20000)));
            'FL':
                begin
                    T.Lines.Filter.SetFilter("Line No.", '20000');
                    Log.Add('filtered');
                end;
            'SV':
                begin
                    T.Lines.Txt.SetValue('s');
                    Log.Add('set');
                end;
            'NW':
                begin
                    T.Lines.New();
                    Log.Add('newed');
                end;
            'AC':
                begin
                    T.Lines.Act.Invoke();
                    Log.Add('invoked');
                end;
            'HA':
                begin
                    T.HA.Invoke();
                    Log.Add('hinvoked');
                end;
            'HM':
                begin
                    T.Memo.SetValue('m');
                    Log.Add('typed m');
                end;
            'HS':
                begin
                    T.Sell.SetValue('H2');
                    Log.Add('typed H2');
                end;
        end;
    end;

    // The cells on a stored part line: the steps, then the part value, Close and the stored rows.
    local procedure Stored(Host: Text; Steps: Text; Expected: Text)
    var
        H: TestPage "RPM PT H";
        F: TestPage "RPM PT F";
        L: TestPage "RPM PT L";
        D: Record "RPM PT Doc";
        Step: Text;
    begin
        Log.Reset('');
        Seed();
        asserterror begin
            H.OpenEdit();
            case Host of
                'F':
                    begin
                        F.Trap();
                        H.AF.Invoke();
                    end;
                // The same page, opened by Page.Run with a record and no RunPageMode action.
                'FR':
                    begin
                        D.Init();
                        D."Sell-to No." := 'H1';
                        D.Insert();
                        F.Trap();
                        Page.Run(Page::"RPM PT F", D);
                    end;
                'L':
                    begin
                        L.Trap();
                        H.AL.Invoke();
                    end;
            end;
            Log.Reset('');
            foreach Step in Steps.Split(' ') do
                case Host of
                    'F', 'FR':
                        StepF(F, Step);
                    'L':
                        StepL(L, Step);
                end;
            Log.Add('TAIL');
            case Host of
                'F', 'FR':
                    begin
                        StepF(F, 'VAL');
                        F.Close();
                    end;
                'L':
                    begin
                        StepL(L, 'VAL');
                        L.Close();
                    end;
            end;
            H.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PTSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    // The Document content part page: a line after each step, then the part value, Close and the stored rows.
    local procedure StoredDoc(Steps: Text; Expected: Text)
    var
        H: TestPage "RPM PT H";
        T: TestPage "RPM PT D";
        Step: Text;
    begin
        Log.Reset('');
        Seed();
        asserterror begin
            H.OpenEdit();
            T.Trap();
            H.AD.Invoke();
            Log.Reset('');
            foreach Step in Steps.Split(' ') do begin
                case Step of
                    'HM':
                        T.Memo.SetValue('m');
                    'HA':
                        T.HA.Invoke();
                end;
                Log.Add('did ' + Step);
            end;
            Log.Add('TAIL');
            Log.Add('v=' + T.Lines.Txt.Value);
            T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PTSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    // A raise on SetValue of Sell (no OnValidate of its own): X page extension, T table subscriber, P page subscriber.
    local procedure Raises(Source: Text; Steps: Text; Expected: Text)
    var
        H: TestPage "RPM PT H";
        E: TestPage "RPM PT E";
        Step: Text;
    begin
        Log.Reset('');
        Seed();
        asserterror begin
            H.OpenEdit();
            E.Trap();
            H.AE.Invoke();
            Log.Reset(Source);
            asserterror E.Sell.SetValue('H2');
            Log.Add('E=' + GetLastErrorText());
            foreach Step in Steps.Split(' ') do
                case Step of
                    'VAL':
                        Log.Add('v=' + E.Lines.Txt.Value);
                    'HR':
                        Log.Add('sell=' + E.Sell.Value + ' memo=' + E.Memo.Value);
                    'HM':
                        begin
                            E.Memo.SetValue('m');
                            Log.Add('typed m');
                        end;
                end;
            E.Close();
            H.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PTSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    // The same raise on a page without a part.
    local procedure RaisesNoPart(Source: Text; Expected: Text)
    var
        H: TestPage "RPM PT H";
        N: TestPage "RPM PT N";
    begin
        Log.Reset('');
        Seed();
        asserterror begin
            H.OpenEdit();
            N.Trap();
            H.AN.Invoke();
            Log.Reset(Source);
            asserterror N.Sell.SetValue('H2');
            Log.Add('E=' + GetLastErrorText());
            Log.Add('sell=' + N.Sell.Value + ' memo=' + N.Memo.Value);
            N.Memo.SetValue('m');
            Log.Add('typed m');
            N.Close();
            H.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PTSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    // The header with Memo as the first control and Sell as the second.
    local procedure Swapped(Host: Text; Typed: Text; Expected: Text)
    var
        H: TestPage "RPM PT H";
        D: TestPage "RPM PT DM";
        F: TestPage "RPM PT FM";
    begin
        Log.Reset('');
        Seed();
        asserterror begin
            H.OpenEdit();
            case Host of
                'D':
                    begin
                        D.Trap();
                        H.ADM.Invoke();
                        Log.Reset('');
                        if Typed = 'HM' then
                            D.Memo.SetValue('m')
                        else
                            D.Sell.SetValue('H2');
                        Log.Add('typed');
                        Log.Add('v=' + D.Lines.Txt.Value);
                        D.Close();
                    end;
                'F':
                    begin
                        F.Trap();
                        H.AFM.Invoke();
                        Log.Reset('');
                        if Typed = 'HM' then
                            F.Memo.SetValue('m')
                        else
                            F.Sell.SetValue('H2');
                        Log.Add('typed');
                        Log.Add('v=' + F.Lines.Txt.Value);
                        F.Close();
                    end;
            end;
            H.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PTSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    [Test] procedure O_D_HM() begin Swapped('D', 'HM', 'typed|ins[,H1,m]|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure O_D_HS() begin Swapped('D', 'HS', 'ins[,H1,]|g c|g c|c c|typed|mod[,H2,]|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure O_F_HM() begin Swapped('F', 'HM', 'typed|v=a1|ins[,H1,m]|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure O_F_HS() begin Swapped('F', 'HS', 'ins[,H1,]|g c|g c|c c|typed|v=c|mod[,H2,]|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;

    [Test] procedure U_D_FI() begin Go('D', 'HS FI', 'g c|g c|c c|typed H2|ins[,H2,]|first=Yes|TAIL|v=c|first=Yes|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure U_D_NW() begin Go('D', 'HS NW', 'g c|g c|c c|typed H2|ins[,H2,]|l.new H2|c |newed|TAIL|v=|g c|g c|c c|first=Yes|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure U_D_SV() begin Go('D', 'HS SV', 'g c|g c|c c|typed H2|ins[,H2,]|set|TAIL|v=s|first=Yes|v=s|l.mod s|CLOSED|row[,H2,]|b|a1|a2|s|END=PTSTOP|'); end;
    [Test] procedure U_D_AC() begin Go('D', 'HS AC', 'g c|g c|c c|typed H2|ins[,H2,]|g c|act c|g c|g c|g c|c c|invoked|TAIL|v=c|first=Yes|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure U_F_FI() begin Go('F', 'HS FI', 'g c|g c|c c|typed H2|first=Yes|TAIL|v=c|first=Yes|v=c|ins[,H2,]|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure U_F_NW() begin Go('F', 'HS NW', 'g c|g c|c c|typed H2|l.new H2|c |newed|TAIL|v=|g c|g c|c c|first=Yes|v=c|ins[,H2,]|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure U_F_SV() begin Go('F', 'HS SV', 'g c|g c|c c|typed H2|ins[,H2,]|set|TAIL|v=s|first=Yes|v=s|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure U_F_AC() begin Go('F', 'HS AC', 'g c|g c|c c|typed H2|ins[,H2,]|g c|act c|g c|g c|g c|c c|invoked|TAIL|v=c|first=Yes|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;

    [Test] procedure T_D_INT_0() begin Go('D', 'INT', 'ins[,H1,]|int=2|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_DEC_0() begin Go('D', 'DEC', 'ins[,H1,]|dec=2.5|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_BOO_0() begin Go('D', 'BOO', 'ins[,H1,]|boo=true|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_DAT_0() begin Go('D', 'DAT', 'ins[,H1,]|dat=2020-01-02|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_DTM_0() begin Go('D', 'DTM', 'ins[,H1,]|dtm=2020-01-02T03:00:00Z|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_TIM_0() begin Go('D', 'TIM', 'ins[,H1,]|tim=03:00:00|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_AEQ_0() begin Go('D', 'AEQ', 'ins[,H1,]|int is 2|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_INT_V() begin Go('D', 'VAL INT', 'ins[,H1,]|v=a1|int=2|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_DEC_V() begin Go('D', 'VAL DEC', 'ins[,H1,]|v=a1|dec=2.5|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_BOO_V() begin Go('D', 'VAL BOO', 'ins[,H1,]|v=a1|boo=true|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_DAT_V() begin Go('D', 'VAL DAT', 'ins[,H1,]|v=a1|dat=2020-01-02|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_DTM_V() begin Go('D', 'VAL DTM', 'ins[,H1,]|v=a1|dtm=2020-01-02T03:00:00Z|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_TIM_V() begin Go('D', 'VAL TIM', 'ins[,H1,]|v=a1|tim=03:00:00|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_D_AEQ_V() begin Go('D', 'VAL AEQ', 'ins[,H1,]|v=a1|int is 2|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_INT_0() begin Go('F', 'INT', 'int=2|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_DEC_0() begin Go('F', 'DEC', 'dec=2.5|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_BOO_0() begin Go('F', 'BOO', 'boo=true|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_DAT_0() begin Go('F', 'DAT', 'dat=2020-01-02|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_DTM_0() begin Go('F', 'DTM', 'dtm=2020-01-02T03:00:00Z|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_TIM_0() begin Go('F', 'TIM', 'tim=03:00:00|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_AEQ_0() begin Go('F', 'AEQ', 'int is 2|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_INT_V() begin Go('F', 'VAL INT', 'v=a1|int=2|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_DEC_V() begin Go('F', 'VAL DEC', 'v=a1|dec=2.5|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_BOO_V() begin Go('F', 'VAL BOO', 'v=a1|boo=true|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_DAT_V() begin Go('F', 'VAL DAT', 'v=a1|dat=2020-01-02|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_DTM_V() begin Go('F', 'VAL DTM', 'v=a1|dtm=2020-01-02T03:00:00Z|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_TIM_V() begin Go('F', 'VAL TIM', 'v=a1|tim=03:00:00|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure T_F_AEQ_V() begin Go('F', 'VAL AEQ', 'v=a1|int is 2|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;

    [Test] procedure S_F_LA() begin Go('F', 'VAL LA', 'v=a1|g a2|g a2|c a2|last=Yes|TAIL|v=a2|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_F_NX() begin Go('F', 'VAL NX', 'v=a1|g a2|g a2|c a2|next=Yes|TAIL|v=a2|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_F_PR() begin Go('F', 'VAL PR', 'v=a1|prev=No|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_F_GK() begin Go('F', 'VAL GK', 'v=a1|g a2|g a2|c a2|goto=Yes|TAIL|v=a2|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_F_FL() begin Go('F', 'VAL FL', 'v=a1|g a2|g a2|c a2|filtered|TAIL|v=a2|first=Yes|v=a2|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_F_SV() begin Go('F', 'VAL SV', 'v=a1|ins[,H1,]|set|TAIL|v=s|first=Yes|v=s|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_F_NW() begin Go('F', 'VAL NW', 'v=a1|l.new H1|c |newed|TAIL|v=|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_F_AC() begin Go('F', 'VAL AC', 'v=a1|ins[,H1,]|g a1|act a1|g a1|g a1|g a2|g a1|g a1|c a1|invoked|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_L_LA() begin Go('L', 'VAL LA', 'v=a1|g a2|g a2|c a2|last=Yes|TAIL|v=a2|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_L_NX() begin Go('L', 'VAL NX', 'v=a1|g a2|g a2|c a2|next=Yes|TAIL|v=a2|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_L_PR() begin Go('L', 'VAL PR', 'v=a1|prev=No|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_L_GK() begin Go('L', 'VAL GK', 'v=a1|g a2|g a2|c a2|goto=Yes|TAIL|v=a2|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_L_FL() begin Go('L', 'VAL FL', 'v=a1|g a2|g a2|c a2|filtered|TAIL|v=a2|first=Yes|v=a2|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_L_SV() begin Go('L', 'VAL SV', 'v=a1|ins[,H1,]|set|TAIL|v=s|first=Yes|v=s|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_L_NW() begin Go('L', 'VAL NW', 'v=a1|l.new H1|c |newed|TAIL|v=|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure S_L_AC() begin Go('L', 'VAL AC', 'v=a1|ins[,H1,]|g a1|act a1|g a1|g a1|g a2|g a1|g a1|c a1|invoked|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure P_F_PR() begin Go('F', 'PR', 'prev=No|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure P_F_FL() begin Go('F', 'FL', 'g a2|g a2|c a2|filtered|TAIL|v=a2|first=Yes|v=a2|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure P_L_PR() begin Go('L', 'PR', 'prev=No|TAIL|v=a1|first=Yes|v=a1|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure P_L_FL() begin Go('L', 'FL', 'g a2|g a2|c a2|filtered|TAIL|v=a2|first=Yes|v=a2|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;

    [Test] procedure H_D_RD() begin Go('D', 'HM VAL', 'ins[,H1,]|typed m|mod[,H1,m]|v=a1|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_D_FI() begin Go('D', 'HM FI', 'ins[,H1,]|typed m|mod[,H1,m]|first=Yes|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_D_NW() begin Go('D', 'HM NW', 'ins[,H1,]|typed m|mod[,H1,m]|l.new H1|c |newed|TAIL|v=|g a1|g a1|c a1|first=Yes|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_D_SV() begin Go('D', 'HM SV', 'ins[,H1,]|typed m|mod[,H1,m]|set|TAIL|v=s|first=Yes|v=s|l.mod s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_D_AC() begin Go('D', 'HM AC', 'ins[,H1,]|typed m|mod[,H1,m]|g a1|act a1|g a1|g a1|g a2|g a1|g a1|c a1|invoked|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_D_H2() begin Go('D', 'HS VAL', 'g c|g c|c c|typed H2|ins[,H2,]|v=c|TAIL|v=c|first=Yes|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_F_RD() begin Go('F', 'HM VAL', 'ins[,H1,]|typed m|v=a1|TAIL|v=a1|first=Yes|v=a1|mod[,H1,m]|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_F_FI() begin Go('F', 'HM FI', 'ins[,H1,]|typed m|first=Yes|TAIL|v=a1|first=Yes|v=a1|mod[,H1,m]|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_F_NW() begin Go('F', 'HM NW', 'ins[,H1,]|typed m|l.new H1|c |newed|TAIL|v=|g a1|g a1|c a1|first=Yes|v=a1|mod[,H1,m]|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_F_SV() begin Go('F', 'HM SV', 'ins[,H1,]|typed m|mod[,H1,m]|set|TAIL|v=s|first=Yes|v=s|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_F_AC() begin Go('F', 'HM AC', 'ins[,H1,]|typed m|mod[,H1,m]|g a1|act a1|g a1|g a1|g a2|g a1|g a1|c a1|invoked|TAIL|v=a1|first=Yes|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure H_F_H2() begin Go('F', 'HS VAL', 'g c|g c|c c|typed H2|v=c|TAIL|v=c|first=Yes|v=c|ins[,H2,]|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;

    // SetValue on a stored part line of a Create host (SV), then moves, Close, the part action, a host action, a host SetValue.
    [Test] procedure V_F_NX() begin Stored('F', 'VAL SV NX', 'v=a1|ins[,H1,]|set|g a2|g a2|c a2|next=Yes|TAIL|v=a2|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_NXPR() begin Stored('F', 'VAL SV NX VAL PR', 'v=a1|ins[,H1,]|set|g a2|g a2|c a2|next=Yes|v=a2|g a1|g a1|c a1|prev=Yes|TAIL|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_PR() begin Stored('F', 'VAL SV PR', 'v=a1|ins[,H1,]|set|prev=No|TAIL|v=s|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_NPR() begin Stored('F', 'VAL NX SV PR', 'v=a1|g a2|g a2|c a2|next=Yes|ins[,H1,]|set|g a1|g a1|c a1|prev=Yes|TAIL|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_LA() begin Stored('F', 'VAL SV LA', 'v=a1|ins[,H1,]|set|g a2|g a2|c a2|last=Yes|TAIL|v=a2|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_GK() begin Stored('F', 'VAL SV GK', 'v=a1|ins[,H1,]|set|g a2|g a2|c a2|goto=Yes|TAIL|v=a2|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_FI() begin Stored('F', 'VAL NX SV FI', 'v=a1|g a2|g a2|c a2|next=Yes|ins[,H1,]|set|g a1|g a1|c a1|first=Yes|TAIL|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_AC() begin Stored('F', 'VAL SV AC', 'v=a1|ins[,H1,]|set|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_HA() begin Stored('F', 'VAL SV HA', 'v=a1|ins[,H1,]|set|l.mod s|hact[,H1,]|cur[,H1,]|g s|g a2|g s|g s|c s|hinvoked|TAIL|v=s|CLOSED|row[,H1,]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_F_SS() begin Stored('F', 'VAL SV SV', 'v=a1|ins[,H1,]|set|set|TAIL|v=s|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_L_NX() begin Stored('L', 'VAL SV NX', 'v=a1|ins[,H1,]|set|g a2|g a2|c a2|next=Yes|TAIL|v=a2|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_L_NPR() begin Stored('L', 'VAL NX SV PR', 'v=a1|g a2|g a2|c a2|next=Yes|ins[,H1,]|set|g a1|g a1|c a1|prev=Yes|TAIL|v=a1|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_L_AC() begin Stored('L', 'VAL SV AC', 'v=a1|ins[,H1,]|set|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure V_L_HA() begin Stored('L', 'VAL SV HA', 'v=a1|ins[,H1,]|set|l.mod s|hact[,H1,]|cur[,H1,]|g s|g a2|g s|g s|c s|hinvoked|TAIL|v=s|CLOSED|row[,H1,]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure W_F_NX() begin Stored('F', 'HM SV NX', 'ins[,H1,]|typed m|mod[,H1,m]|set|g a2|g a2|c a2|next=Yes|TAIL|v=a2|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure W_F_PR() begin Stored('F', 'HM SV PR', 'ins[,H1,]|typed m|mod[,H1,m]|set|prev=No|TAIL|v=s|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure W_F_AC() begin Stored('F', 'HM SV AC', 'ins[,H1,]|typed m|mod[,H1,m]|set|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure W_F_HA() begin Stored('F', 'HM SV HA', 'ins[,H1,]|typed m|mod[,H1,m]|set|l.mod s|hact[,H1,m]|cur[,H1,m]|g s|g a2|g s|g s|c s|hinvoked|TAIL|v=s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure U_F_SVNX() begin Stored('F', 'HS SV NX', 'g c|g c|c c|typed H2|ins[,H2,]|set|next=No|TAIL|v=s|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure U_F_SVAC() begin Stored('F', 'HS SV AC', 'g c|g c|c c|typed H2|ins[,H2,]|set|l.mod s|g s|act s|g s|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H2,]|b|a1|a2|s|END=PTSTOP|'); end;
    [Test] procedure X_F_NN() begin Stored('F', 'VAL NX NX', 'v=a1|g a2|g a2|c a2|next=Yes|next=No|TAIL|v=a2|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure X_L_NN() begin Stored('L', 'VAL NX NX', 'v=a1|g a2|g a2|c a2|next=Yes|next=No|TAIL|v=a2|CLOSED|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure X_F_UN() begin Stored('F', 'HS NX', 'g c|g c|c c|typed H2|next=No|TAIL|v=c|ins[,H2,]|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure X_F_NNAC() begin Stored('F', 'VAL NX SV NX AC', 'v=a1|g a2|g a2|c a2|next=Yes|ins[,H1,]|set|next=No|l.mod s|g s|act s|g s|g s|g a1|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,]|b|a1|s|c|END=PTSTOP|'); end;
    [Test] procedure X_F_PRAC() begin Stored('F', 'VAL SV PR AC', 'v=a1|ins[,H1,]|set|prev=No|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure X_F_FIAC() begin Stored('F', 'VAL SV FI AC', 'v=a1|ins[,H1,]|set|first=Yes|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure X_F_NXAC() begin Stored('F', 'VAL SV NX AC', 'v=a1|ins[,H1,]|set|g a2|g a2|c a2|next=Yes|g a2|act a2|g a2|g a2|g a1|g a2|g a2|c a2|invoked|TAIL|v=a2|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure X_F_ACPR() begin Stored('F', 'VAL SV AC PR', 'v=a1|ins[,H1,]|set|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|prev=No|TAIL|v=s|CLOSED|row[,H1,]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure X_F_HM() begin Stored('F', 'VAL SV HM', 'v=a1|ins[,H1,]|set|typed m|TAIL|v=s|mod[,H1,m]|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure X_F_HMAC() begin Stored('F', 'VAL SV HM AC', 'v=a1|ins[,H1,]|set|typed m|mod[,H1,m]|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_F_HMHA() begin Stored('F', 'VAL SV HM HA', 'v=a1|ins[,H1,]|set|typed m|l.mod s|mod[,H1,m]|hact[,H1,m]|cur[,H1,m]|g s|g a2|g s|g s|c s|hinvoked|TAIL|v=s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_F_HMNX() begin Stored('F', 'VAL SV HM NX', 'v=a1|ins[,H1,]|set|typed m|g a2|g a2|c a2|next=Yes|TAIL|v=a2|mod[,H1,m]|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_F_HMPR() begin Stored('F', 'VAL SV HM PR', 'v=a1|ins[,H1,]|set|typed m|prev=No|TAIL|v=s|mod[,H1,m]|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_F_HMSV() begin Stored('F', 'VAL SV HM SV AC', 'v=a1|ins[,H1,]|set|typed m|mod[,H1,m]|set|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_F_HMHM() begin Stored('F', 'VAL SV HM HM AC', 'v=a1|ins[,H1,]|set|typed m|typed m|mod[,H1,m]|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_F_HS() begin Stored('F', 'VAL SV HS', 'v=a1|ins[,H1,]|set|g c|g c|c c|typed H2|TAIL|v=c|mod[,H2,]|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_F_HSAC() begin Stored('F', 'VAL SV HS AC', 'v=a1|ins[,H1,]|set|g c|g c|c c|typed H2|mod[,H2,]|g c|act c|g c|g c|g c|c c|invoked|TAIL|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_F_HSHA() begin Stored('F', 'VAL SV HS HA', 'v=a1|ins[,H1,]|set|g c|g c|c c|typed H2|mod[,H2,]|hact[,H2,]|mod[,H1,]|cur[,H1,]|g a2|g a1|g a2|g a2|c a2|hinvoked|TAIL|v=a2|CLOSED|row[,H1,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_L_HM() begin Stored('L', 'VAL SV HM', 'v=a1|ins[,H1,]|set|typed m|TAIL|v=s|mod[,H1,m]|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_L_HMAC() begin Stored('L', 'VAL SV HM AC', 'v=a1|ins[,H1,]|set|typed m|mod[,H1,m]|l.mod s|g s|act s|g s|g s|g a2|g s|g s|c s|invoked|TAIL|v=s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_L_HMHA() begin Stored('L', 'VAL SV HM HA', 'v=a1|ins[,H1,]|set|typed m|l.mod s|mod[,H1,m]|hact[,H1,m]|cur[,H1,m]|g s|g a2|g s|g s|c s|hinvoked|TAIL|v=s|CLOSED|row[,H1,m]|b|s|a2|c|END=PTSTOP|'); end;
    [Test] procedure Y_L_HSAC() begin Stored('L', 'VAL SV HS AC', 'v=a1|ins[,H1,]|set|g c|g c|c c|typed H2|mod[,H2,]|g c|act c|g c|g c|g c|c c|invoked|TAIL|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Z_F_A() begin Stored('F', 'HM HA', 'ins[,H1,]|typed m|mod[,H1,m]|hact[,H1,m]|cur[,H1,m]|g a1|g a2|g a1|g a1|c a1|hinvoked|TAIL|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Z_R_A() begin Stored('FR', 'VAL HM HA', 'v=a1|typed m|mod[,H1,m]|hact[,H1,m]|cur[,H1,m]|g a1|g a2|g a1|g a1|c a1|hinvoked|TAIL|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Z_R_C() begin Stored('FR', 'VAL HS HA', 'v=a1|g c|g c|c c|typed H2|mod[,H2,]|hact[,H2,]|cur[,H2,]|g c|g c|c c|hinvoked|TAIL|v=c|CLOSED|row[,H2,]|b|a1|a2|c|END=PTSTOP|'); end;
    [Test] procedure Q_D_A() begin StoredDoc('HM HA', 'ins[,H1,]|did HM|mod[,H1,m]|hact[,H1,m]|cur[,H1,m]|g a1|g a2|g a1|g a1|c a1|did HA|TAIL|v=a1|CLOSED|row[,H1,m]|b|a1|a2|c|END=PTSTOP|'); end;

    // A save that AL code asks for in a FactBox part (objects in RunPageModeCreatePartSave.al).
    [Test] procedure C_Get_CL() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameGet.SetValue('N1'); PSClose(P, 'v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_Get_CL() var P: TestPage "RPM PS Host"; begin PSEdit(P); P.Info.NameGet.SetValue('N1'); PSClose(P, 'v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_Get_NX() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameGet.SetValue('N1'); PSNext(P, 'v{N0,} t{N0,} true nx{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_Get_NX() var P: TestPage "RPM PS Host"; begin PSEdit(P); P.Info.NameGet.SetValue('N1'); PSNext(P, 'v{N0,} t{N0,} true nx{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_Save_CL() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameSave.SetValue('N1'); PSClose(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure E_Save_CL() var P: TestPage "RPM PS Host"; begin PSEdit(P); P.Info.NameSave.SetValue('N1'); PSClose(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure C_Save_NX() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameSave.SetValue('N1'); PSNext(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} true nx{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure E_Save_NX() var P: TestPage "RPM PS Host"; begin PSEdit(P); P.Info.NameSave.SetValue('N1'); PSNext(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} true nx{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure C_UpdT_CL() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameUpdT.SetValue('N1'); PSClose(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure E_UpdT_CL() var P: TestPage "RPM PS Host"; begin PSEdit(P); P.Info.NameUpdT.SetValue('N1'); PSClose(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure C_UpdT_NX() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameUpdT.SetValue('N1'); PSNext(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} true nx{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure E_UpdT_NX() var P: TestPage "RPM PS Host"; begin PSEdit(P); P.Info.NameUpdT.SetValue('N1'); PSNext(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} true nx{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure C_Upd_CL() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameUpd.SetValue('N1'); PSClose(P, 'p.mod[1,N0>N1] r.mod[1,N1,] v{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure C_UpdF_CL() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameUpdF.SetValue('N1'); PSClose(P, 'v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_UpdF_CL() var P: TestPage "RPM PS Host"; begin PSEdit(P); P.Info.NameUpdF.SetValue('N1'); PSClose(P, 'v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_UpdF_NX() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.NameUpdF.SetValue('N1'); PSNext(P, 'v{N0,} t{N0,} true nx{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_UpdF_NX() var P: TestPage "RPM PS Host"; begin PSEdit(P); P.Info.NameUpdF.SetValue('N1'); PSNext(P, 'v{N0,} t{N0,} true nx{N0,} t{N0,} end{N0,} '); end;

    // A pending edit of Name, then another control of the part.
    [Test] procedure C_N_ExtraSave() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.ExtraSave.SetValue('X1'); PSClose(P, 'p{N0,} p.mod[1,N1>N1] r.mod[1,N1,X1] v{N1,X1} t{N1,X1} end{N1,X1} '); end;
    [Test] procedure E_N_ExtraSave() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.Info.ExtraSave.SetValue('X1'); PSClose(P, 'p{N0,} p.mod[1,N1>N1] r.mod[1,N1,X1] v{N1,X1} t{N1,X1} end{N1,X1} '); end;
    [Test] procedure C_N_ExtraGet() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.ExtraGet.SetValue('X1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_Var() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.PageVar.SetValue('X1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_N_Var() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.Info.PageVar.SetValue('X1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_Var_NX() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.PageVar.SetValue('X1'); PSNext(P, 'p{N0,} v{N0,} t{N0,} true nx{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_VarSave() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.PageVarSave.SetValue('X1'); PSClose(P, 'p{N0,} p.mod[1,N1>N1] r.mod[1,N1,] v{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure E_N_VarSave() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.Info.PageVarSave.SetValue('X1'); PSClose(P, 'p{N0,} p.mod[1,N1>N1] r.mod[1,N1,] v{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure C_N_VarUpdT() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.PageVarUpdT.SetValue('X1'); PSClose(P, 'p{N0,} p.mod[1,N1>N1] r.mod[1,N1,] v{N1,} t{N1,} end{N1,} '); end;
    [Test] procedure C_N_VarUpdF() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.PageVarUpdF.SetValue('X1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_Var() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.PageVar.SetValue('X1'); PSClose(P, 'v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_VarUpdT() var P: TestPage "RPM PS Host"; begin PSCreate(P); P.Info.PageVarUpdT.SetValue('X1'); PSClose(P, 'v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_Lookup() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.NameLookup.Lookup(); PSClose(P, 'p{N0,} lk{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_N_Lookup() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.Info.NameLookup.Lookup(); PSClose(P, 'p{N0,} lk{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_Assist() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.NameLookup.AssistEdit(); PSClose(P, 'p{N0,} ae{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_N_Assist() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.Info.NameLookup.AssistEdit(); PSClose(P, 'p{N0,} ae{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_Drill() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.NameDrill.DrillDown(); PSClose(P, 'p{N0,} dd{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_N_Drill() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.Info.NameDrill.DrillDown(); PSClose(P, 'p{N0,} dd{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_Filter() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.Filter.SetFilter("Line No.", '1..2'); PSClose(P, 'p{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_N_Filter() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.Info.Filter.SetFilter("Line No.", '1..2'); PSClose(P, 'p{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_GoToKey() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.Info.GoToKey('P1', 2); PSClose(P, 'p{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_N_GoToKey() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.Info.GoToKey('P1', 2); PSClose(P, 'p{N0,} t{N0,} end{N0,} '); end;

    // A pending edit of Name in the part, then a host control whose code saves.
    [Test] procedure C_N_HostUpdT() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.ShipUpdT.SetValue('S1'); PSClose(P, 'p{N0,} t.mod[S1] v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure E_N_HostUpdT() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.ShipUpdT.SetValue('S1'); PSClose(P, 'p{N0,} t.mod[S1] v{N0,} t{N0,} end{N0,} '); end;
    [Test] procedure C_N_HostPartSave() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.ShipPartSave.SetValue('S1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,} '); end;
    [Test] procedure E_N_HostPartSave() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.ShipPartSave.SetValue('S1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,} '); end;
    [Test] procedure C_N_HostPartUpdT() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.ShipPartUpdT.SetValue('S1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,} '); end;
    [Test] procedure E_N_HostPartUpdT() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.ShipPartUpdT.SetValue('S1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,} '); end;
    [Test] procedure C_N_HostPartUpdF() var P: TestPage "RPM PS Host"; begin PSCreate(P); PSPend(P); P.ShipPartUpdF.SetValue('S1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,} '); end;
    [Test] procedure E_N_HostPartUpdF() var P: TestPage "RPM PS Host"; begin PSEdit(P); PSPend(P); P.ShipPartUpdF.SetValue('S1'); PSClose(P, 'p{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,} '); end;

    // A typed header value, then a header action.
    [Test] procedure R_Plain() var P: TestPage "RPM PS Plain"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS Plain", PSRec); PSPlain(P, 'sv{} t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;
    [Test] procedure T_Plain() var P: TestPage "RPM PS Plain"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS Plain", PSTemp); PSPlain(P, 'sv{none} t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{S1} '); end;
    [Test] procedure T_Plain_DbRow() var P: TestPage "RPM PS Plain"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS Plain", PSTemp); PSPlain(P, 'sv{} t.mod[S1] act[rec=S1] db{} tmp{S1} act{} end{} caller{S1} '); end;
    [Test] procedure C_Plain() var P: TestPage "RPM PS Plain"; begin PSDocStart(false); PSLauncher.OpenEdit(); P.Trap(); PSLauncher.NewPlain.Invoke(); P."No.".SetValue('D1'); PSPlain(P, 'sv{} t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;
    [Test] procedure E_Plain() var P: TestPage "RPM PS Plain"; begin PSDocStart(true); P.OpenEdit(); P.GoToRecord(PSRec); PSPlain(P, 'sv{} t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;

    [Test] procedure R_Mod() var P: TestPage "RPM PS Mod"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS Mod", PSRec); PSMod(P, 'sv{} h.mod[S1] t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;
    [Test] procedure T_Mod() var P: TestPage "RPM PS Mod"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS Mod", PSTemp); PSMod(P, 'sv{none} h.mod[S1] t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{S1} '); end;
    [Test] procedure C_Mod() var P: TestPage "RPM PS Mod"; begin PSDocStart(false); PSLauncher.OpenEdit(); P.Trap(); PSLauncher.NewMod.Invoke(); P."No.".SetValue('D1'); PSMod(P, 'sv{} h.mod[S1] t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;
    [Test] procedure E_Mod() var P: TestPage "RPM PS Mod"; begin PSDocStart(true); P.OpenEdit(); P.GoToRecord(PSRec); PSMod(P, 'sv{} h.mod[S1] t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;

    [Test] procedure R_ModF() var P: TestPage "RPM PS ModF"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS ModF", PSRec); PSModF(P, 'sv{} h.mod[S1] act[rec=S1] db{} act{} end{} caller{} '); end;
    [Test] procedure T_ModF() var P: TestPage "RPM PS ModF"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS ModF", PSTemp); PSModF(P, 'sv{none} h.mod[S1] act[rec=S1] db{none} tmp{} act{none} end{none} caller{} '); end;
    [Test] procedure C_ModF() var P: TestPage "RPM PS ModF"; begin PSDocStart(false); PSLauncher.OpenEdit(); P.Trap(); PSLauncher.NewModF.Invoke(); P."No.".SetValue('D1'); PSModF(P, 'sv{} h.mod[S1] act[rec=S1] db{} act{} end{} caller{} '); end;
    [Test] procedure E_ModF() var P: TestPage "RPM PS ModF"; begin PSDocStart(true); P.OpenEdit(); P.GoToRecord(PSRec); PSModF(P, 'sv{} h.mod[S1] act[rec=S1] db{} act{} end{} caller{} '); end;

    [Test] procedure R_Ext() var P: TestPage "RPM PS Ext"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS Ext", PSRec); PSExt(P, 'sv{} x.mod[S1] t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;
    [Test] procedure T_Ext() var P: TestPage "RPM PS Ext"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS Ext", PSTemp); PSExt(P, 'sv{none} x.mod[S1] t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{S1} '); end;
    [Test] procedure C_Ext() var P: TestPage "RPM PS Ext"; begin PSDocStart(false); PSLauncher.OpenEdit(); P.Trap(); PSLauncher.NewExt.Invoke(); P."No.".SetValue('D1'); PSExt(P, 'sv{} x.mod[S1] t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;
    [Test] procedure E_Ext() var P: TestPage "RPM PS Ext"; begin PSDocStart(true); P.OpenEdit(); P.GoToRecord(PSRec); PSExt(P, 'sv{} x.mod[S1] t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;

    [Test] procedure R_ExtF() var P: TestPage "RPM PS ExtF"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS ExtF", PSRec); PSExtF(P, 'sv{} x.mod[S1] act[rec=S1] db{} act{} end{} caller{} '); end;
    [Test] procedure T_ExtF() var P: TestPage "RPM PS ExtF"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS ExtF", PSTemp); PSExtF(P, 'sv{none} x.mod[S1] act[rec=S1] db{none} tmp{} act{none} end{none} caller{} '); end;
    [Test] procedure C_ExtF() var P: TestPage "RPM PS ExtF"; begin PSDocStart(false); PSLauncher.OpenEdit(); P.Trap(); PSLauncher.NewExtF.Invoke(); P."No.".SetValue('D1'); PSExtF(P, 'sv{} x.mod[S1] act[rec=S1] db{} act{} end{} caller{} '); end;
    [Test] procedure E_ExtF() var P: TestPage "RPM PS ExtF"; begin PSDocStart(true); P.OpenEdit(); P.GoToRecord(PSRec); PSExtF(P, 'sv{} x.mod[S1] act[rec=S1] db{} act{} end{} caller{} '); end;

    [Test] procedure R_TPlain() var P: TestPage "RPM PS TPlain"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS TPlain", PSRec); PSTPlain(P, 'sv{} t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;
    [Test] procedure T_TPlain() var P: TestPage "RPM PS TPlain"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS TPlain", PSTemp); PSTPlain(P, 'sv{none} t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{S1} '); end;
    [Test] procedure P_TPlain() var P: TestPage "RPM PS TPlain"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS TPlain"); PSTPlain(P, 'sv{none} t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{} '); end;
    [Test] procedure C_TPlain() var P: TestPage "RPM PS TPlain"; begin PSDocStart(false); PSLauncher.OpenEdit(); P.Trap(); PSLauncher.NewTPlain.Invoke(); P."No.".SetValue('D2'); PSTPlain(P, 'sv{none} t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{} '); end;
    [Test] procedure E_TPlain() var P: TestPage "RPM PS TPlain"; begin PSDocStart(false); P.OpenEdit(); PSTPlain(P, 'sv{none} t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{} '); end;

    [Test] procedure R_TMod() var P: TestPage "RPM PS TMod"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS TMod", PSRec); PSTMod(P, 'sv{} h.mod[S1] t.mod[S1] act[rec=S1] db{S1} act{S1} end{S1} caller{} '); end;
    [Test] procedure T_TMod() var P: TestPage "RPM PS TMod"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS TMod", PSTemp); PSTMod(P, 'sv{none} h.mod[S1] t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{S1} '); end;
    [Test] procedure C_TMod() var P: TestPage "RPM PS TMod"; begin PSDocStart(false); PSLauncher.OpenEdit(); P.Trap(); PSLauncher.NewTMod.Invoke(); P."No.".SetValue('D2'); PSTMod(P, 'sv{none} h.mod[S1] t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{} '); end;
    [Test] procedure E_TMod() var P: TestPage "RPM PS TMod"; begin PSDocStart(false); P.OpenEdit(); PSTMod(P, 'sv{none} h.mod[S1] t.mod[S1] act[rec=S1] db{none} tmp{S1} act{none} end{none} caller{} '); end;

    [Test] procedure R_TModF() var P: TestPage "RPM PS TModF"; begin PSDocStart(true); P.Trap(); Page.Run(Page::"RPM PS TModF", PSRec); PSTModF(P, 'sv{} h.mod[S1] act[rec=S1] db{} act{} end{} caller{} '); end;
    [Test] procedure T_TModF() var P: TestPage "RPM PS TModF"; begin PSDocStart(false); P.Trap(); Page.Run(Page::"RPM PS TModF", PSTemp); PSTModF(P, 'sv{none} h.mod[S1] act[rec=S1] db{none} tmp{} act{none} end{none} caller{} '); end;
    [Test] procedure C_TModF() var P: TestPage "RPM PS TModF"; begin PSDocStart(false); PSLauncher.OpenEdit(); P.Trap(); PSLauncher.NewTModF.Invoke(); P."No.".SetValue('D2'); PSTModF(P, 'sv{none} h.mod[S1] act[rec=S1] db{none} tmp{} act{none} end{none} caller{} '); end;
    [Test] procedure E_TModF() var P: TestPage "RPM PS TModF"; begin PSDocStart(false); P.OpenEdit(); PSTModF(P, 'sv{none} h.mod[S1] act[rec=S1] db{none} tmp{} act{none} end{none} caller{} '); end;

    [TryFunction]
    local procedure PSCloseLauncher()
    begin
        PSLauncher.Close();
    end;

    local procedure PSCreate(var P: TestPage "RPM PS Host")
    begin
        PSStart();
        PSLauncher.OpenEdit();
        P.Trap();
        PSLauncher.NewHost.Invoke();
    end;

    local procedure PSEdit(var P: TestPage "RPM PS Host")
    var
        D: Record "RPM PS Doc";
    begin
        PSStart();
        D."No." := 'D1';
        D.PartKey := 'P1';
        D.Insert();
        P.OpenEdit();
        P.GoToRecord(D);
    end;

    local procedure PSPend(var P: TestPage "RPM PS Host")
    begin
        P.Info.Name.SetValue('N1');
        PSLog.Row('p');
    end;

    local procedure PSClose(var P: TestPage "RPM PS Host"; Expected: Text)
    begin
        PSLog.Row('t');
        P.Close();
        PSLog.Row('end');
        Assert.AreEqual(Expected, PSLog.Get(), 'log');
    end;

    local procedure PSNext(var P: TestPage "RPM PS Host"; Expected: Text)
    begin
        PSLog.Row('t');
        PSLog.Add(Format(P.Info.Next(), 0, 9));
        PSLog.Row('nx');
        PSClose(P, Expected);
    end;

    local procedure PSStart()
    var
        D: Record "RPM PS Doc";
        R: Record "RPM PS Row";
    begin
        if PSCloseLauncher() then;
        D.DeleteAll();
        R.DeleteAll();
        R.PartKey := 'P1';
        R.Name := 'N0';
        R."Line No." := 1;
        R.Insert();
        R."Line No." := 2;
        R.Insert();
        PSLog.Reset();
    end;

    local procedure PSPlain(var P: TestPage "RPM PS Plain"; Expected: Text)
    begin
        P.Ship.SetValue('S1');
        PSLog.Doc('sv');
        P.HostAct.Invoke();
        PSLog.Doc('act');
        P.Close();
        PSDone(Expected);
    end;

    local procedure PSMod(var P: TestPage "RPM PS Mod"; Expected: Text)
    begin
        P.Ship.SetValue('S1');
        PSLog.Doc('sv');
        P.HostAct.Invoke();
        PSLog.Doc('act');
        P.Close();
        PSDone(Expected);
    end;

    local procedure PSModF(var P: TestPage "RPM PS ModF"; Expected: Text)
    begin
        P.Ship.SetValue('S1');
        PSLog.Doc('sv');
        P.HostAct.Invoke();
        PSLog.Doc('act');
        P.Close();
        PSDone(Expected);
    end;

    local procedure PSExt(var P: TestPage "RPM PS Ext"; Expected: Text)
    begin
        P.Ship.SetValue('S1');
        PSLog.Doc('sv');
        P.HostAct.Invoke();
        PSLog.Doc('act');
        P.Close();
        PSDone(Expected);
    end;

    local procedure PSExtF(var P: TestPage "RPM PS ExtF"; Expected: Text)
    begin
        P.Ship.SetValue('S1');
        PSLog.Doc('sv');
        P.HostAct.Invoke();
        PSLog.Doc('act');
        P.Close();
        PSDone(Expected);
    end;

    local procedure PSTPlain(var P: TestPage "RPM PS TPlain"; Expected: Text)
    begin
        P.Ship.SetValue('S1');
        PSLog.Doc('sv');
        P.HostAct.Invoke();
        PSLog.Doc('act');
        P.Close();
        PSDone(Expected);
    end;

    local procedure PSTMod(var P: TestPage "RPM PS TMod"; Expected: Text)
    begin
        P.Ship.SetValue('S1');
        PSLog.Doc('sv');
        P.HostAct.Invoke();
        PSLog.Doc('act');
        P.Close();
        PSDone(Expected);
    end;

    local procedure PSTModF(var P: TestPage "RPM PS TModF"; Expected: Text)
    begin
        P.Ship.SetValue('S1');
        PSLog.Doc('sv');
        P.HostAct.Invoke();
        PSLog.Doc('act');
        P.Close();
        PSDone(Expected);
    end;

    local procedure PSDone(Expected: Text)
    begin
        PSLog.Doc('end');
        if PSTemp.Get('D1') then
            PSLog.Add(StrSubstNo('caller{%1}', PSTemp.Ship));
        Assert.AreEqual(Expected, PSLog.Get(), 'log');
    end;

    local procedure PSDocStart(DbRow: Boolean)
    var
        D: Record "RPM PS Doc";
        R: Record "RPM PS Row";
    begin
        if PSCloseLauncher() then;
        D.DeleteAll();
        R.DeleteAll();
        R.PartKey := 'P1';
        R."Line No." := 1;
        R.Name := 'N0';
        R.Insert();
        PSTemp.DeleteAll();
        PSTemp.Init();
        PSTemp."No." := 'D1';
        PSTemp.PartKey := 'P1';
        PSTemp.Insert();
        if DbRow then begin
            PSRec.Init();
            PSRec."No." := 'D1';
            PSRec.PartKey := 'P1';
            PSRec.Insert();
        end;
        PSLog.Reset();
    end;

    // The tests that raise while a value is typed stay last: run before the stored-line tests that type into the header, they made BC's test client end in a NullReferenceException.
    [Test] procedure X_N_X() begin RaisesNoPart('X', 'raise X|E=Validation error for Field: Sell,  Message = ''PT boom X''|sell= memo=|raise X|typed m|ins[,,m]|raise X|CLOSED|row[,,m]|END=PTSTOP|'); end;
    [Test] procedure X_N_T() begin RaisesNoPart('T', 'raise T|E=Validation error for Field: Sell,  Message = ''PT boom T''|sell= memo=|raise T|typed m|ins[,,m]|raise T|CLOSED|row[,,m]|END=PTSTOP|'); end;
    [Test] procedure X_N_P() begin RaisesNoPart('P', 'raise P|E=Validation error for Field: Sell,  Message = ''PT boom P''|sell= memo=|raise P|typed m|ins[,,m]|raise P|CLOSED|row[,,m]|END=PTSTOP|'); end;
    [Test] procedure X_X_R() begin Raises('X', 'VAL HR', 'raise X|E=Validation error for Field: Sell,  Message = ''PT boom X''|v=b|sell= memo=|CLOSED|END=PTSTOP|'); end;
    [Test] procedure X_X_W() begin Raises('X', 'HM VAL', 'raise X|E=Validation error for Field: Sell,  Message = ''PT boom X''|raise X|typed m|ins[,,m]|raise X|v=b|CLOSED|row[,,m]|END=PTSTOP|'); end;
    [Test] procedure X_T_R() begin Raises('T', 'VAL HR', 'raise T|E=Validation error for Field: Sell,  Message = ''PT boom T''|v=b|sell= memo=|CLOSED|END=PTSTOP|'); end;
    [Test] procedure X_T_W() begin Raises('T', 'HM VAL', 'raise T|E=Validation error for Field: Sell,  Message = ''PT boom T''|raise T|typed m|ins[,,m]|raise T|v=b|CLOSED|row[,,m]|END=PTSTOP|'); end;
    [Test] procedure X_P_R() begin Raises('P', 'VAL HR', 'raise P|E=Validation error for Field: Sell,  Message = ''PT boom P''|v=b|sell= memo=|CLOSED|END=PTSTOP|'); end;
    [Test] procedure X_P_W() begin Raises('P', 'HM VAL', 'raise P|E=Validation error for Field: Sell,  Message = ''PT boom P''|raise P|typed m|ins[,,m]|raise P|v=b|CLOSED|row[,,m]|END=PTSTOP|'); end;
}
