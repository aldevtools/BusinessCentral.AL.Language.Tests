// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 62250 to 62260 (TP CL Row, TP CL Child, TP CL Log, TP CL Card and four Card variants,
//   TP CL Kids, TP CL Editable List, TP CL Tests; the Card TP CL Card Id, object 62264, is at the end of the file)
// Probe: from al-runner issue 10498 and the review of its pull request 10503. Companion of HandedFilterPageFacts.al. Two questions that file only
//   touches: (A) where a Card lands after one of its actions filters the row it shows away, from every start row and for every body of the action
//   (SetRange alone, with FindFirst, FindLast, CurrPage.Update(false), Modify of a field, Get of another key, Next), and for a Card with a part, with
//   field triggers, with Editable = false, with OnAfterGetRecord, opened with OpenEdit; (B) where the blank new line of an editable List opened by
//   Page.Run(Id, Rec) sits, and what TestPage.Filter.GetFilter reads, for different filter sets on Option, Boolean, Integer and Code fields.
// Area: a table of Id, Flag (Boolean: false, true, false, true), Opt (Option Quote, Order, Invoice: Quote, Order, Order, Invoice), Num (10, 20, 30,
//   40), Tag (Code: A1, B2, C3, D4) and Txt, rows 1 to 4; a child table for the part; one Card with nine actions, four Card variants with the action
//   SetRangeOnly (Rec.SetRange(Flag, true)); one editable List. Every cell seeds the rows again, so a Modify does not reach the next cell.
// Facts (BC 29.0 measured locally, 27.5 and 28.5 by the corpus CI):
//   1. After the action the Card shows the row Rec stands on when the action ends. When that row passes the new filter the Card stays on it; when it
//      does not, the Card shows the first row after it that does (row 1 and row 3 with SetRange(Flag, true) land on 2 and 4). Rows that pass (2 and 4)
//      stay. Opened with OpenEdit or OpenView the Card lands the same.
//   2. The action body decides what Rec stands on: FindFirst lands on 2 and FindLast on 4 from every start row; CurrPage.Update(false) and the plain
//      SetRange land as in 1; Rec.Next() moves Rec to the next match (1 lands on 2, 2 on 4, 3 on 4) and from the last match it stays there (4 stays
//      on 4); Rec.Get(2) lands on 2 and Rec.Get(1) (a row that does not pass) lands on 2, from every start row. Modify of Txt on the shown row shows the
//      new text when the row passes (rows 2 and 4 read M) and lands on the next match when it does not (the text is not shown). A Modify that sets
//      Flag to true makes the row pass: rows 1 and 3 stay on themselves.
//   3. Next on the TestPage after the landing moves inside the filtered rows.
//   4. A Card with a part: the part shows the child rows of the row the Card landed on. A Card with field triggers (OnValidate) does not run them. A
//      Card with Editable = false (OpenView and OpenEdit) lands as the others. A Card with OnAfterGetRecord and OnAfterGetCurrRecord logs the
//      calls of the step: see the cells for the order and the count.
//   5. An editable List opened by Page.Run(Id, Rec) walks the rows that match the filter and then one blank line (Id 0) as its last row, whatever
//      the filter set (an Option filter next to a Code range, to a Boolean or an Integer range, a range or two values of an Option, a Boolean or a
//      Code filter alone), and with no filter (an empty record, no record, OpenEdit) after all rows. The blank line does not take a value from the
//      filter: it reads Flag false, the first Option member (Quote), Num 0 and an empty Tag.
//   6. TestPage.Filter.GetFilter on these pages reads the number of a Boolean or an Option value (Flag 1 or 0, Opt 0, 1, 2), a range of Option
//      members as numbers (0..1), an Integer or Code range as written, and a filter of two Option values (SetFilter with %1|%2) by the member names
//      (Order|Invoice). 7. Calls after a landing (tests Calls_*, the end of the codeunit; one call on a Card that landed after its action filtered the row away, opened at row 1 and at row 4): GoToKey to a row inside the filter returns true and moves, to a row outside it returns false and the Card stays on the landed row; First and Last move to the first and last match, Previous moves back one match and returns false on the first; a second Invoke of the same action stays on the landed row, an action ending with FindFirst or FindLast lands on 2 or 4, and Modify of Txt shows the text on the landed row; Filter.SetFilter re-lands on the first row that passes (Flag 0 shows row 1, Flag 1 row 2, Id 2..4 next to Flag 1 row 2) and a filter no row passes reads empty field values without an error; Editable() is false for OpenView and true for OpenEdit on the page and its controls, Visible() true; Close then OpenView on the same variable opens on row 1 with no filter text. When the landing found no row (SetRange(Id, 9)) the Card closes and every call (GoToKey, First, Last, Previous, Invoke, Filter.SetFilter, Editable, Visible, Caption, a field read, Close) raises TestPageNotOpened (The TestPage is not open.); OpenView on the same variable reopens on row 1.
// local object: the pages and the log codeunit are the shape the test checks (a Card whose action sets a filter, a part, a trigger, an editable List).
// Observation form: every test ends in Verify(); the values are what BC produced.
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)


table 62250 "TP CL Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
        field(3; Opt; Option)
        {
            OptionMembers = Quote,"Order",Invoice;
        }
        field(4; Num; Integer) { }
        field(5; Tag; Code[10]) { }
        field(6; Txt; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 62251 "TP CL Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Label; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// What the triggers of the pages did during one step of a test.
codeunit 62252 "TP CL Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Clear(Entries);
        exit(Result);
    end;
}

page 62253 "TP CL Card"
{
    PageType = Card;
    SourceTable = "TP CL Row";
    ApplicationArea = All;
    Caption = 'TP CL Card';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetRangeOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                end;
            }
            action(FindFirstAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    if Rec.FindFirst() then;
                end;
            }
            action(FindLastAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    if Rec.FindLast() then;
                end;
            }
            action(UpdateAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    CurrPage.Update(false);
                end;
            }
            action(ModifyTxt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    Rec.Txt := 'M';
                    Rec.Modify();
                end;
            }
            action(ModifyFlag)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    Rec.Flag := true;
                    Rec.Modify();
                end;
            }
            action(GetTwo)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    Rec.Get(2);
                end;
            }
            action(GetOne)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    Rec.Get(1);
                end;
            }
            action(NextAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    if Rec.Next() = 0 then;
                end;
            }
        }
    }
}

page 62254 "TP CL Kids"
{
    PageType = ListPart;
    SourceTable = "TP CL Child";
    ApplicationArea = All;
    Caption = 'TP CL Kids';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LabelCtl; Rec.Label) { ApplicationArea = All; }
            }
        }
    }
}

page 62255 "TP CL Card Part"
{
    PageType = Card;
    SourceTable = "TP CL Row";
    ApplicationArea = All;
    Caption = 'TP CL Card Part';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            }
            part(Kids; "TP CL Kids")
            {
                ApplicationArea = All;
                SubPageLink = RowId = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetRangeOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                end;
            }
        }
    }
}

page 62256 "TP CL Card Trigger"
{
    PageType = Card;
    SourceTable = "TP CL Row";
    ApplicationArea = All;
    Caption = 'TP CL Card Trigger';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate-flag');
                    end;
                }
                field(TxtCtl; Rec.Txt)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate-txt');
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetRangeOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                end;
            }
        }
    }

    var
        Log: Codeunit "TP CL Log";
}

page 62257 "TP CL Card ReadOnly"
{
    PageType = Card;
    SourceTable = "TP CL Row";
    ApplicationArea = All;
    Caption = 'TP CL Card ReadOnly';
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetRangeOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                end;
            }
        }
    }
}

page 62258 "TP CL Card Events"
{
    PageType = Card;
    SourceTable = "TP CL Row";
    ApplicationArea = All;
    Caption = 'TP CL Card Events';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetRangeOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                end;
            }
        }
    }

    var
        Log: Codeunit "TP CL Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;
}

page 62259 "TP CL Editable List"
{
    PageType = List;
    SourceTable = "TP CL Row";
    ApplicationArea = All;
    Caption = 'TP CL Editable List';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(NumCtl; Rec.Num) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 62260 "TP CL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP CL Log";

    local procedure Seed()
    var
        Row: Record "TP CL Row";
        Child: Record "TP CL Child";
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        Log.Take();
        ClearLastError();
        AddRow(1, false, Row.Opt::Quote, 10, 'A1', 'Alpha one');
        AddRow(2, true, Row.Opt::"Order", 20, 'B2', 'Beta two');
        AddRow(3, false, Row.Opt::"Order", 30, 'C3', 'Gamma');
        AddRow(4, true, Row.Opt::Invoice, 40, 'D4', 'Delta');
        AddChild(1, 1, 'k1a');
        AddChild(2, 1, 'k1b');
        AddChild(3, 2, 'k2a');
        AddChild(4, 2, 'k2b');
        AddChild(5, 4, 'k4a');
    end;

    local procedure AddRow(NewId: Integer; NewFlag: Boolean; NewOpt: Option; NewNum: Integer; NewTag: Code[10]; NewTxt: Text[30])
    var
        Row: Record "TP CL Row";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Flag := NewFlag;
        Row.Opt := NewOpt;
        Row.Num := NewNum;
        Row.Tag := NewTag;
        Row.Txt := NewTxt;
        Row.Insert();
    end;

    local procedure AddChild(NewId: Integer; NewRowId: Integer; NewLabel: Text[20])
    var
        Child: Record "TP CL Child";
    begin
        Child.Init();
        Child.Id := NewId;
        Child.RowId := NewRowId;
        Child.Label := NewLabel;
        Child.Insert();
    end;

    // The Boolean words are the session language's; the observations say <yes> and <no> for Format(true) and Format(false), as whole words only.
    local procedure Note(var Observer: Codeunit "Probe Observer"; ObservedName: Text; Value: Text)
    begin
        Observer.Observe(ObservedName, ReplaceWord(ReplaceWord(Value, Format(true), '<yes>'), Format(false), '<no>'));
    end;

    local procedure ReplaceWord(Value: Text; Word: Text; Placeholder: Text): Text
    var
        Result: Text;
        Start: Integer;
        Pos: Integer;
        AfterWord: Integer;
    begin
        Start := 1;
        while Start <= StrLen(Value) do begin
            Pos := Value.IndexOf(Word, Start);
            if Pos = 0 then
                exit(Result + CopyStr(Value, Start));
            AfterWord := Pos + StrLen(Word);
            Result += CopyStr(Value, Start, Pos - Start);
            if NoLetterAt(Value, Pos - 1) and NoLetterAt(Value, AfterWord) then
                Result += Placeholder
            else
                Result += Word;
            Start := AfterWord;
        end;
        exit(Result);
    end;

    local procedure NoLetterAt(Value: Text; Index: Integer): Boolean
    var
        Character: Text;
    begin
        if (Index < 1) or (Index > StrLen(Value)) then
            exit(true);
        Character := CopyStr(Value, Index, 1);
        exit(Character.ToUpper() = Character.ToLower());
    end;

    [TryFunction]
    local procedure ReadsBase(var C: TestPage "TP CL Card"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.FlagCtl.Value() + ' txt=' + C.TxtCtl.Value() + ' flag filter=' + C.Filter.GetFilter(Flag);
    end;

    local procedure ReadBase(var C: TestPage "TP CL Card"): Text
    var
        Result: Text;
    begin
        if ReadsBase(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure NextBase(var C: TestPage "TP CL Card"; var Moved: Boolean)
    begin
        Moved := C.Next();
    end;

    [TryFunction]
    local procedure CloseBase(var C: TestPage "TP CL Card")
    begin
        C.Close();
    end;

    [TryFunction]
    local procedure ReadsPart(var C: TestPage "TP CL Card Part"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.FlagCtl.Value() + ' txt=' + C.TxtCtl.Value() + ' flag filter=' + C.Filter.GetFilter(Flag) + ' kids=' + KidsOfPart(C);
    end;

    local procedure ReadPart(var C: TestPage "TP CL Card Part"): Text
    var
        Result: Text;
    begin
        if ReadsPart(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure NextPart(var C: TestPage "TP CL Card Part"; var Moved: Boolean)
    begin
        Moved := C.Next();
    end;

    [TryFunction]
    local procedure ClosePart(var C: TestPage "TP CL Card Part")
    begin
        C.Close();
    end;

    local procedure KidsOfPart(var C: TestPage "TP CL Card Part"): Text
    var
        Kids: Text;
    begin
        if C.Kids.First() then
            repeat
                Kids += C.Kids.LabelCtl.Value() + ',';
            until not C.Kids.Next();
        if Kids = '' then
            Kids := 'none';
        exit(Kids);
    end;

    [TryFunction]
    local procedure ReadsTrigger(var C: TestPage "TP CL Card Trigger"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.FlagCtl.Value() + ' txt=' + C.TxtCtl.Value() + ' flag filter=' + C.Filter.GetFilter(Flag) + ' log=' + Log.Take();
    end;

    local procedure ReadTrigger(var C: TestPage "TP CL Card Trigger"): Text
    var
        Result: Text;
    begin
        if ReadsTrigger(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure NextTrigger(var C: TestPage "TP CL Card Trigger"; var Moved: Boolean)
    begin
        Moved := C.Next();
    end;

    [TryFunction]
    local procedure CloseTrigger(var C: TestPage "TP CL Card Trigger")
    begin
        C.Close();
    end;

    [TryFunction]
    local procedure ReadsRO(var C: TestPage "TP CL Card ReadOnly"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.FlagCtl.Value() + ' txt=' + C.TxtCtl.Value() + ' flag filter=' + C.Filter.GetFilter(Flag);
    end;

    local procedure ReadRO(var C: TestPage "TP CL Card ReadOnly"): Text
    var
        Result: Text;
    begin
        if ReadsRO(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure NextRO(var C: TestPage "TP CL Card ReadOnly"; var Moved: Boolean)
    begin
        Moved := C.Next();
    end;

    [TryFunction]
    local procedure CloseRO(var C: TestPage "TP CL Card ReadOnly")
    begin
        C.Close();
    end;

    [TryFunction]
    local procedure ReadsEvents(var C: TestPage "TP CL Card Events"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.FlagCtl.Value() + ' txt=' + C.TxtCtl.Value() + ' flag filter=' + C.Filter.GetFilter(Flag) + ' log=' + Log.Take();
    end;

    local procedure ReadEvents(var C: TestPage "TP CL Card Events"): Text
    var
        Result: Text;
    begin
        if ReadsEvents(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure NextEvents(var C: TestPage "TP CL Card Events"; var Moved: Boolean)
    begin
        Moved := C.Next();
    end;

    [TryFunction]
    local procedure CloseEvents(var C: TestPage "TP CL Card Events")
    begin
        C.Close();
    end;

    local procedure LandBase(StartId: Integer; Edit: Boolean; Act: Text): Text
    var
        C: TestPage "TP CL Card";
        Result: Text;
        Moved: Boolean;
    begin
        Seed();
        if Edit then
            C.OpenEdit()
        else
            C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + ReadBase(C);
        case Act of
            'a1':
                C.SetRangeOnly.Invoke();
            'a2':
                C.FindFirstAct.Invoke();
            'a3':
                C.FindLastAct.Invoke();
            'a4':
                C.UpdateAct.Invoke();
            'a5':
                C.ModifyTxt.Invoke();
            'a5f':
                C.ModifyFlag.Invoke();
            'a6p':
                C.GetTwo.Invoke();
            'a6n':
                C.GetOne.Invoke();
            'a7':
                C.NextAct.Invoke();
        end;
        Result += ' | after ' + ReadBase(C);
        if not NextBase(C, Moved) then
            Result += ' | next error: ' + GetLastErrorText()
        else
            if Moved then
                Result += ' | next ' + ReadBase(C)
            else
                Result += ' | next none';
        if not CloseBase(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    local procedure LandPart(StartId: Integer; Edit: Boolean): Text
    var
        C: TestPage "TP CL Card Part";
        Result: Text;
        Moved: Boolean;
    begin
        Seed();
        if Edit then
            C.OpenEdit()
        else
            C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + ReadPart(C);
        C.SetRangeOnly.Invoke();
        Result += ' | after ' + ReadPart(C);
        if not NextPart(C, Moved) then
            Result += ' | next error: ' + GetLastErrorText()
        else
            if Moved then
                Result += ' | next ' + ReadPart(C)
            else
                Result += ' | next none';
        if not ClosePart(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    local procedure LandTrigger(StartId: Integer; Edit: Boolean): Text
    var
        C: TestPage "TP CL Card Trigger";
        Result: Text;
        Moved: Boolean;
    begin
        Seed();
        if Edit then
            C.OpenEdit()
        else
            C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + ReadTrigger(C);
        C.SetRangeOnly.Invoke();
        Result += ' | after ' + ReadTrigger(C);
        if not NextTrigger(C, Moved) then
            Result += ' | next error: ' + GetLastErrorText()
        else
            if Moved then
                Result += ' | next ' + ReadTrigger(C)
            else
                Result += ' | next none';
        if not CloseTrigger(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    local procedure LandRO(StartId: Integer; Edit: Boolean): Text
    var
        C: TestPage "TP CL Card ReadOnly";
        Result: Text;
        Moved: Boolean;
    begin
        Seed();
        if Edit then
            C.OpenEdit()
        else
            C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + ReadRO(C);
        C.SetRangeOnly.Invoke();
        Result += ' | after ' + ReadRO(C);
        if not NextRO(C, Moved) then
            Result += ' | next error: ' + GetLastErrorText()
        else
            if Moved then
                Result += ' | next ' + ReadRO(C)
            else
                Result += ' | next none';
        if not CloseRO(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    local procedure LandEvents(StartId: Integer; Edit: Boolean): Text
    var
        C: TestPage "TP CL Card Events";
        Result: Text;
        Moved: Boolean;
    begin
        Seed();
        if Edit then
            C.OpenEdit()
        else
            C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + ReadEvents(C);
        C.SetRangeOnly.Invoke();
        Result += ' | after ' + ReadEvents(C);
        if not NextEvents(C, Moved) then
            Result += ' | next error: ' + GetLastErrorText()
        else
            if Moved then
                Result += ' | next ' + ReadEvents(C)
            else
                Result += ' | next none';
        if not CloseEvents(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    [Test]
    procedure Card_A1_SetRange()
    // CLAIM: after the action Rec.SetRange(Flag, true) the Card stays on a row that passes the filter (rows 2 and 4) and lands on the next row that does (rows 1 and 3 land on 2 and 4); Next then moves inside the filtered rows (header facts 1 and 3).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a1', LandBase(1, false, 'a1'));
        Note(Observer, 'row 2, a1', LandBase(2, false, 'a1'));
        Note(Observer, 'row 3, a1', LandBase(3, false, 'a1'));
        Note(Observer, 'row 4, a1', LandBase(4, false, 'a1'));
        Observer.Expect('row 1, a1', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2, a1', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3, a1', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 4, a1', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A2_FindFirst()
    // CLAIM: when the action ends with FindFirst the Card lands on row 2 from every start row (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a2', LandBase(1, false, 'a2'));
        Note(Observer, 'row 2, a2', LandBase(2, false, 'a2'));
        Note(Observer, 'row 3, a2', LandBase(3, false, 'a2'));
        Note(Observer, 'row 4, a2', LandBase(4, false, 'a2'));
        Observer.Expect('row 1, a2', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2, a2', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3, a2', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 4, a2', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A3_FindLast()
    // CLAIM: when the action ends with FindLast the Card lands on row 4 from every start row (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a3', LandBase(1, false, 'a3'));
        Note(Observer, 'row 2, a3', LandBase(2, false, 'a3'));
        Note(Observer, 'row 3, a3', LandBase(3, false, 'a3'));
        Note(Observer, 'row 4, a3', LandBase(4, false, 'a3'));
        Observer.Expect('row 1, a3', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 2, a3', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 3, a3', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 4, a3', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A4_Update()
    // CLAIM: CurrPage.Update(false) after the SetRange lands as the plain SetRange does (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a4', LandBase(1, false, 'a4'));
        Note(Observer, 'row 2, a4', LandBase(2, false, 'a4'));
        Note(Observer, 'row 3, a4', LandBase(3, false, 'a4'));
        Note(Observer, 'row 4, a4', LandBase(4, false, 'a4'));
        Observer.Expect('row 1, a4', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2, a4', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3, a4', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 4, a4', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A5_ModifyTxt()
    // CLAIM: a Modify of Txt on the shown row shows the new text when the row passes the filter (rows 2 and 4 read M) and lands on the next match when it does not (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a5', LandBase(1, false, 'a5'));
        Note(Observer, 'row 2, a5', LandBase(2, false, 'a5'));
        Note(Observer, 'row 3, a5', LandBase(3, false, 'a5'));
        Note(Observer, 'row 4, a5', LandBase(4, false, 'a5'));
        Observer.Expect('row 1, a5', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2, a5', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=M flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3, a5', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 4, a5', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=M flag filter=1 | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A5F_ModifyFlag()
    // CLAIM: a Modify that sets Flag to true makes the row pass the filter, so rows 1 and 3 stay on themselves (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a5f', LandBase(1, false, 'a5f'));
        Note(Observer, 'row 2, a5f', LandBase(2, false, 'a5f'));
        Note(Observer, 'row 3, a5f', LandBase(3, false, 'a5f'));
        Note(Observer, 'row 4, a5f', LandBase(4, false, 'a5f'));
        Observer.Expect('row 1, a5f', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=1 flag=<yes> txt=Alpha one flag filter=1 | next id=2 flag=<yes> txt=Beta two flag filter=1');
        Observer.Expect('row 2, a5f', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3, a5f', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=3 flag=<yes> txt=Gamma flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 4, a5f', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A6_GetOther()
    // CLAIM: Rec.Get(2) lands on 2, and Rec.Get(1), a row that does not pass, also lands on 2, from every start row (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a6p', LandBase(1, false, 'a6p'));
        Note(Observer, 'row 2, a6p', LandBase(2, false, 'a6p'));
        Note(Observer, 'row 3, a6p', LandBase(3, false, 'a6p'));
        Note(Observer, 'row 4, a6p', LandBase(4, false, 'a6p'));
        Note(Observer, 'row 1, a6n', LandBase(1, false, 'a6n'));
        Note(Observer, 'row 2, a6n', LandBase(2, false, 'a6n'));
        Note(Observer, 'row 3, a6n', LandBase(3, false, 'a6n'));
        Note(Observer, 'row 4, a6n', LandBase(4, false, 'a6n'));
        Observer.Expect('row 1, a6p', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2, a6p', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3, a6p', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 4, a6p', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 1, a6n', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2, a6n', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3, a6n', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 4, a6n', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A7_Next()
    // CLAIM: Rec.Next() in the action moves Rec to the next match (1 lands on 2, 2 on 4, 3 on 4) and stays on 4 from the last match (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a7', LandBase(1, false, 'a7'));
        Note(Observer, 'row 2, a7', LandBase(2, false, 'a7'));
        Note(Observer, 'row 3, a7', LandBase(3, false, 'a7'));
        Note(Observer, 'row 4, a7', LandBase(4, false, 'a7'));
        Observer.Expect('row 1, a7', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2, a7', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 3, a7', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 4, a7', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A1_SetRange_OpenEdit()
    // CLAIM: a Card opened with OpenEdit lands after the SetRange action as one opened with OpenView (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1, a1', LandBase(1, true, 'a1'));
        Note(Observer, 'row 2, a1', LandBase(2, true, 'a1'));
        Note(Observer, 'row 3, a1', LandBase(3, true, 'a1'));
        Note(Observer, 'row 4, a1', LandBase(4, true, 'a1'));
        Observer.Expect('row 1, a1', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2, a1', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3, a1', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 4, a1', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A1_WithPart()
    // CLAIM: a Card with a part shows the child rows of the row the Card landed on (k1a,k1b / k2a,k2b / none / k4a), and lands as the others (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1', LandPart(1, false));
        Note(Observer, 'row 2', LandPart(2, false));
        Note(Observer, 'row 3', LandPart(3, false));
        Note(Observer, 'row 4', LandPart(4, false));
        Observer.Expect('row 1', 'start id=1 flag=<no> txt=Alpha one flag filter= kids=k1a,k1b, | after id=2 flag=<yes> txt=Beta two flag filter=1 kids=k2a,k2b, | next id=4 flag=<yes> txt=Delta flag filter=1 kids=k4a,');
        Observer.Expect('row 2', 'start id=2 flag=<yes> txt=Beta two flag filter= kids=k2a,k2b, | after id=2 flag=<yes> txt=Beta two flag filter=1 kids=k2a,k2b, | next id=4 flag=<yes> txt=Delta flag filter=1 kids=k4a,');
        Observer.Expect('row 3', 'start id=3 flag=<no> txt=Gamma flag filter= kids=none | after id=4 flag=<yes> txt=Delta flag filter=1 kids=k4a, | next none');
        Observer.Expect('row 4', 'start id=4 flag=<yes> txt=Delta flag filter= kids=k4a, | after id=4 flag=<yes> txt=Delta flag filter=1 kids=k4a, | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A1_FieldTriggers()
    // CLAIM: a Card with field triggers (OnValidate) does not run them when the action filters (the log stays empty), and lands as the others (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1', LandTrigger(1, false));
        Note(Observer, 'row 2', LandTrigger(2, false));
        Note(Observer, 'row 3', LandTrigger(3, false));
        Note(Observer, 'row 4', LandTrigger(4, false));
        Observer.Expect('row 1', 'start id=1 flag=<no> txt=Alpha one flag filter= log= | after id=2 flag=<yes> txt=Beta two flag filter=1 log= | next id=4 flag=<yes> txt=Delta flag filter=1 log=');
        Observer.Expect('row 2', 'start id=2 flag=<yes> txt=Beta two flag filter= log= | after id=2 flag=<yes> txt=Beta two flag filter=1 log= | next id=4 flag=<yes> txt=Delta flag filter=1 log=');
        Observer.Expect('row 3', 'start id=3 flag=<no> txt=Gamma flag filter= log= | after id=4 flag=<yes> txt=Delta flag filter=1 log= | next none');
        Observer.Expect('row 4', 'start id=4 flag=<yes> txt=Delta flag filter= log= | after id=4 flag=<yes> txt=Delta flag filter=1 log= | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A1_NotEditable()
    // CLAIM: a Card with Editable = false, opened with OpenView, lands as the others (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1', LandRO(1, false));
        Note(Observer, 'row 2', LandRO(2, false));
        Note(Observer, 'row 3', LandRO(3, false));
        Note(Observer, 'row 4', LandRO(4, false));
        Observer.Expect('row 1', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 4', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A1_AfterGetRecord()
    // CLAIM: a Card with OnAfterGetRecord and OnAfterGetCurrRecord logs the calls of the step in the order and count the cells give, and lands as the others (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1', LandEvents(1, false));
        Note(Observer, 'row 2', LandEvents(2, false));
        Note(Observer, 'row 3', LandEvents(3, false));
        Note(Observer, 'row 4', LandEvents(4, false));
        Observer.Expect('row 1', 'start id=1 flag=<no> txt=Alpha one flag filter= log=R1 C1  | after id=2 flag=<yes> txt=Beta two flag filter=1 log=R1 R2 R2 C2  | next id=4 flag=<yes> txt=Delta flag filter=1 log=R4 C4 ');
        Observer.Expect('row 2', 'start id=2 flag=<yes> txt=Beta two flag filter= log=R1 C1 R1 C1 R2 C2  | after id=2 flag=<yes> txt=Beta two flag filter=1 log=R2 R2 R2 C2  | next id=4 flag=<yes> txt=Delta flag filter=1 log=R4 C4 ');
        Observer.Expect('row 3', 'start id=3 flag=<no> txt=Gamma flag filter= log=R1 C1 R1 C1 R2 C2 R3 C3  | after id=4 flag=<yes> txt=Delta flag filter=1 log=R3 R4 R4 C4  | next none');
        Observer.Expect('row 4', 'start id=4 flag=<yes> txt=Delta flag filter= log=R1 C1 R1 C1 R2 C2 R3 C3 R4 C4  | after id=4 flag=<yes> txt=Delta flag filter=1 log=R4 R4 R4 C4  | next none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_A1_NotEditable_OpenEdit()
    // CLAIM: a Card with Editable = false, opened with OpenEdit, lands as the others (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'row 1', LandRO(1, true));
        Note(Observer, 'row 2', LandRO(2, true));
        Note(Observer, 'row 3', LandRO(3, true));
        Note(Observer, 'row 4', LandRO(4, true));
        Observer.Expect('row 1', 'start id=1 flag=<no> txt=Alpha one flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 2', 'start id=2 flag=<yes> txt=Beta two flag filter= | after id=2 flag=<yes> txt=Beta two flag filter=1 | next id=4 flag=<yes> txt=Delta flag filter=1');
        Observer.Expect('row 3', 'start id=3 flag=<no> txt=Gamma flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Expect('row 4', 'start id=4 flag=<yes> txt=Delta flag filter= | after id=4 flag=<yes> txt=Delta flag filter=1 | next none');
        Observer.Verify();
    end;

    local procedure ApplyCell(var Row: Record "TP CL Row"; Cell: Text)
    begin
        case Cell of
            'b1a':
                Row.SetRange(Opt, Row.Opt::"Order");
            'b1b':
                Row.SetRange(Opt, Row.Opt::Quote);
            'b1c':
                Row.SetRange(Opt, Row.Opt::Invoice);
            'b2a':
                begin
                    Row.SetRange(Opt, Row.Opt::"Order");
                    Row.SetRange(Flag, true);
                end;
            'b2b':
                begin
                    Row.SetRange(Opt, Row.Opt::"Order");
                    Row.SetRange(Flag, false);
                end;
            'b3':
                begin
                    Row.SetRange(Opt, Row.Opt::"Order");
                    Row.SetRange(Num, 25, 45);
                end;
            'b4a':
                Row.SetRange(Opt, Row.Opt::Quote, Row.Opt::"Order");
            'b4b':
                Row.SetFilter(Opt, '%1|%2', Row.Opt::"Order", Row.Opt::Invoice);
            'b5a':
                Row.SetRange(Flag, true);
            'b5b':
                Row.SetRange(Flag, false);
            'b6':
                Row.SetRange(Tag, 'B2', 'C3');
            'b8':
                Row.SetRange(Num, 15, 35);
            'b9':
                Row.SetRange(Tag, 'C3');
        end;
    end;

    local procedure ReadsEL(var P: TestPage "TP CL Editable List"): Text
    var
        Rows: Text;
    begin
        if P.First() then
            repeat
                Rows += P.IdCtl.Value() + ':' + P.FlagCtl.Value() + ':' + P.OptCtl.Value() + ':' + P.NumCtl.Value() + ':' + P.TagCtl.Value() + ',';
            until not P.Next();
        if Rows = '' then
            Rows := 'none';
        exit('flag=' + P.Filter.GetFilter(Flag) + ' opt=' + P.Filter.GetFilter(Opt) + ' num=' + P.Filter.GetFilter(Num) + ' tag=' + P.Filter.GetFilter(Tag) + ' rows=' + Rows);
    end;

    local procedure RunEL(Cell: Text): Text
    var
        Row: Record "TP CL Row";
        P: TestPage "TP CL Editable List";
        Result: Text;
    begin
        Seed();
        ApplyCell(Row, Cell);
        P.Trap();
        Page.Run(Page::"TP CL Editable List", Row);
        Result := ReadsEL(P);
        P.Close();
        exit(Result);
    end;

    local procedure NoRecordEL(): Text
    var
        P: TestPage "TP CL Editable List";
        Result: Text;
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"TP CL Editable List");
        Result := ReadsEL(P);
        P.Close();
        exit(Result);
    end;

    local procedure OpenEditEL(): Text
    var
        P: TestPage "TP CL Editable List";
        Result: Text;
    begin
        Seed();
        P.OpenEdit();
        Result := ReadsEL(P);
        P.Close();
        exit(Result);
    end;

    [Test]
    procedure EditableList_OptionCells()
    // CLAIM: an editable List opened by Page.Run(Id, Rec) with an Option filter (alone, or next to a Boolean) walks the matching rows and then one blank line (Id 0), and TestPage.Filter.GetFilter reads the Option and Boolean as numbers (header facts 5 and 6).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'b1a Opt Order', RunEL('b1a'));
        Note(Observer, 'b1b Opt Quote', RunEL('b1b'));
        Note(Observer, 'b1c Opt Invoice', RunEL('b1c'));
        Note(Observer, 'b2a Opt Order, Flag true', RunEL('b2a'));
        Note(Observer, 'b2b Opt Order, Flag false', RunEL('b2b'));
        Observer.Expect('b1a Opt Order', 'flag= opt=1 num= tag= rows=2:<yes>:Order:20:B2,3:<no>:Order:30:C3,0:<no>:Quote:0:,');
        Observer.Expect('b1b Opt Quote', 'flag= opt=0 num= tag= rows=1:<no>:Quote:10:A1,0:<no>:Quote:0:,');
        Observer.Expect('b1c Opt Invoice', 'flag= opt=2 num= tag= rows=4:<yes>:Invoice:40:D4,0:<no>:Quote:0:,');
        Observer.Expect('b2a Opt Order, Flag true', 'flag=1 opt=1 num= tag= rows=2:<yes>:Order:20:B2,0:<no>:Quote:0:,');
        Observer.Expect('b2b Opt Order, Flag false', 'flag=0 opt=1 num= tag= rows=3:<no>:Order:30:C3,0:<no>:Quote:0:,');
        Observer.Verify();
    end;

    [Test]
    procedure EditableList_OptionRangeCells()
    // CLAIM: an editable List with an Option next to an Integer range, a range of two Option members or two Option values walks the matching rows and then the blank line, and the filters read 0..1, 25..45 and Order|Invoice (header facts 5 and 6).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'b3 Opt Order, Num 25..45', RunEL('b3'));
        Note(Observer, 'b4a Opt Quote..Order', RunEL('b4a'));
        Note(Observer, 'b4b Opt Order|Invoice', RunEL('b4b'));
        Observer.Expect('b3 Opt Order, Num 25..45', 'flag= opt=1 num=25..45 tag= rows=3:<no>:Order:30:C3,0:<no>:Quote:0:,');
        Observer.Expect('b4a Opt Quote..Order', 'flag= opt=0..1 num= tag= rows=1:<no>:Quote:10:A1,2:<yes>:Order:20:B2,3:<no>:Order:30:C3,0:<no>:Quote:0:,');
        Observer.Expect('b4b Opt Order|Invoice', 'flag= opt=Order|Invoice num= tag= rows=2:<yes>:Order:20:B2,3:<no>:Order:30:C3,4:<yes>:Invoice:40:D4,0:<no>:Quote:0:,');
        Observer.Verify();
    end;

    [Test]
    procedure EditableList_OtherCells()
    // CLAIM: an editable List with a Boolean, a Code range or an Integer range alone walks the matching rows and then the blank line, and the filters read as the number or as written (header facts 5 and 6).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'b5a Flag true', RunEL('b5a'));
        Note(Observer, 'b5b Flag false', RunEL('b5b'));
        Note(Observer, 'b6 Tag B2..C3', RunEL('b6'));
        Note(Observer, 'b8 Num 15..35', RunEL('b8'));
        Note(Observer, 'b9 Tag C3', RunEL('b9'));
        Observer.Expect('b5a Flag true', 'flag=1 opt= num= tag= rows=2:<yes>:Order:20:B2,4:<yes>:Invoice:40:D4,0:<no>:Quote:0:,');
        Observer.Expect('b5b Flag false', 'flag=0 opt= num= tag= rows=1:<no>:Quote:10:A1,3:<no>:Order:30:C3,0:<no>:Quote:0:,');
        Observer.Expect('b6 Tag B2..C3', 'flag= opt= num= tag=B2..C3 rows=2:<yes>:Order:20:B2,3:<no>:Order:30:C3,0:<no>:Quote:0:,');
        Observer.Expect('b8 Num 15..35', 'flag= opt= num=15..35 tag= rows=2:<yes>:Order:20:B2,3:<no>:Order:30:C3,0:<no>:Quote:0:,');
        Observer.Expect('b9 Tag C3', 'flag= opt= num= tag=C3 rows=3:<no>:Order:30:C3,0:<no>:Quote:0:,');
        Observer.Verify();
    end;

    [Test]
    procedure EditableList_NoFilter()
    // CLAIM: an editable List opened with an empty record, with no record or with OpenEdit walks all rows and then the blank line, which reads Flag false, the first Option member, Num 0 and an empty Tag (header fact 5).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'b7 empty record', RunEL('b7'));
        Note(Observer, 'b7b no record', NoRecordEL());
        Note(Observer, 'b7c OpenEdit', OpenEditEL());
        Observer.Expect('b7 empty record', 'flag= opt= num= tag= rows=1:<no>:Quote:10:A1,2:<yes>:Order:20:B2,3:<no>:Order:30:C3,4:<yes>:Invoice:40:D4,0:<no>:Quote:0:,');
        Observer.Expect('b7b no record', 'flag= opt= num= tag= rows=1:<no>:Quote:10:A1,2:<yes>:Order:20:B2,3:<no>:Order:30:C3,4:<yes>:Invoice:40:D4,0:<no>:Quote:0:,');
        Observer.Expect('b7c OpenEdit', 'flag= opt= num= tag= rows=1:<no>:Quote:10:A1,2:<yes>:Order:20:B2,3:<no>:Order:30:C3,4:<yes>:Invoice:40:D4,0:<no>:Quote:0:,');
        Observer.Verify();
    end;

    // ---- Calls after a landing: one call on a Card that has landed after an action filtered the row it showed away (the tests Calls_*, at the end).
    [TryFunction]
    local procedure ReadsCF(var C: TestPage "TP CL Card"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.FlagCtl.Value() + ' txt=' + C.TxtCtl.Value() + ' id filter=' + C.Filter.GetFilter(Id) + ' flag filter=' + C.Filter.GetFilter(Flag);
    end;

    local procedure ReadCF(var C: TestPage "TP CL Card"): Text
    var
        Result: Text;
    begin
        if ReadsCF(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure CloseCF(var C: TestPage "TP CL Card")
    begin
        C.Close();
    end;

    [TryFunction]
    local procedure OpenCF(var C: TestPage "TP CL Card")
    begin
        C.OpenView();
    end;

    [TryFunction]
    local procedure GoCF(var C: TestPage "TP CL Card"; KeyId: Integer; var Ret: Text)
    begin
        Ret := Format(C.GoToKey(KeyId));
    end;

    [TryFunction]
    local procedure DoCF(var C: TestPage "TP CL Card"; Call: Text; var Ret: Text)
    begin
        case Call of
            'goto1':
                Ret := 'goto ' + Format(C.GoToKey(1));
            'goto2':
                Ret := 'goto ' + Format(C.GoToKey(2));
            'goto3':
                Ret := 'goto ' + Format(C.GoToKey(3));
            'goto4':
                Ret := 'goto ' + Format(C.GoToKey(4));
            'first':
                Ret := 'first ' + Format(C.First());
            'last':
                Ret := 'last ' + Format(C.Last());
            'previous':
                Ret := 'previous ' + Format(C.Previous());
            'next':
                Ret := 'next ' + Format(C.Next());
            'inv-same':
                begin
                    C.SetRangeOnly.Invoke();
                    Ret := 'invoked';
                end;
            'inv-first':
                begin
                    C.FindFirstAct.Invoke();
                    Ret := 'invoked';
                end;
            'inv-last':
                begin
                    C.FindLastAct.Invoke();
                    Ret := 'invoked';
                end;
            'inv-update':
                begin
                    C.UpdateAct.Invoke();
                    Ret := 'invoked';
                end;
            'inv-modtxt':
                begin
                    C.ModifyTxt.Invoke();
                    Ret := 'invoked';
                end;
            'sf-flag0':
                begin
                    C.Filter.SetFilter(Flag, '0');
                    Ret := 'filter set';
                end;
            'sf-flag1':
                begin
                    C.Filter.SetFilter(Flag, '1');
                    Ret := 'filter set';
                end;
            'sf-id2to4':
                begin
                    C.Filter.SetFilter(Id, '2..4');
                    Ret := 'filter set';
                end;
            'sf-id3':
                begin
                    C.Filter.SetFilter(Id, '3');
                    Ret := 'filter set';
                end;
            'sf-id1':
                begin
                    C.Filter.SetFilter(Id, '1');
                    Ret := 'filter set';
                end;
            'props':
                Ret := 'flag editable=' + Format(C.FlagCtl.Editable()) + ' visible=' + Format(C.FlagCtl.Visible()) + ' caption=' + C.FlagCtl.Caption() + ' | id editable=' + Format(C.IdCtl.Editable()) + ' visible=' + Format(C.IdCtl.Visible()) + ' caption=' + C.IdCtl.Caption() + ' | txt editable=' + Format(C.TxtCtl.Editable()) + ' visible=' + Format(C.TxtCtl.Visible()) + ' | page editable=' + Format(C.Editable());
        end;
    end;

    local procedure ReopenCF(var C: TestPage "TP CL Card"): Text
    var
        Result: Text;
        Ret: Text;
    begin
        if CloseCF(C) then
            Result := 'closed'
        else
            Result := 'close error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        if OpenCF(C) then
            Result += ' | opened ' + ReadCF(C)
        else
            Result += ' | open error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        if GoCF(C, 2, Ret) then
            Result += ' | goto 2 ' + Ret + ' ' + ReadCF(C)
        else
            Result += ' | goto 2 error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        exit(Result);
    end;

    local procedure CallAfterLandF(StartId: Integer; Edit: Boolean; Act: Text; Call: Text): Text
    var
        C: TestPage "TP CL Card";
        Result: Text;
        Ret: Text;
    begin
        Seed();
        if Edit then
            C.OpenEdit()
        else
            C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + ReadCF(C);
        case Act of
            'a':
                C.SetRangeOnly.Invoke();
        end;
        Result += ' | landed ' + ReadCF(C);
        if Call = 'reopen' then
            Result += ' | ' + ReopenCF(C)
        else begin
            if DoCF(C, Call, Ret) then
                Result += ' | call ' + Ret
            else
                Result += ' | call error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
            Result += ' | then ' + ReadCF(C);
        end;
        if not CloseCF(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    // ---- Calls after a landing: one call on a Card that has landed after an action filtered the row it showed away (the tests Calls_*, at the end).
    [TryFunction]
    local procedure ReadsCI(var C: TestPage "TP CL Card Id"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.FlagCtl.Value() + ' txt=' + C.TxtCtl.Value() + ' id filter=' + C.Filter.GetFilter(Id) + ' flag filter=' + C.Filter.GetFilter(Flag);
    end;

    local procedure ReadCI(var C: TestPage "TP CL Card Id"): Text
    var
        Result: Text;
    begin
        if ReadsCI(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure CloseCI(var C: TestPage "TP CL Card Id")
    begin
        C.Close();
    end;

    [TryFunction]
    local procedure OpenCI(var C: TestPage "TP CL Card Id")
    begin
        C.OpenView();
    end;

    [TryFunction]
    local procedure GoCI(var C: TestPage "TP CL Card Id"; KeyId: Integer; var Ret: Text)
    begin
        Ret := Format(C.GoToKey(KeyId));
    end;

    [TryFunction]
    local procedure DoCI(var C: TestPage "TP CL Card Id"; Call: Text; var Ret: Text)
    begin
        case Call of
            'goto1':
                Ret := 'goto ' + Format(C.GoToKey(1));
            'goto2':
                Ret := 'goto ' + Format(C.GoToKey(2));
            'goto3':
                Ret := 'goto ' + Format(C.GoToKey(3));
            'goto4':
                Ret := 'goto ' + Format(C.GoToKey(4));
            'first':
                Ret := 'first ' + Format(C.First());
            'last':
                Ret := 'last ' + Format(C.Last());
            'previous':
                Ret := 'previous ' + Format(C.Previous());
            'next':
                Ret := 'next ' + Format(C.Next());
            'inv-same':
                begin
                    C.IdThree.Invoke();
                    Ret := 'invoked';
                end;
            'inv-nine':
                begin
                    C.IdNine.Invoke();
                    Ret := 'invoked';
                end;
            'inv-range':
                begin
                    C.IdTwoToThree.Invoke();
                    Ret := 'invoked';
                end;
            'sf-flag0':
                begin
                    C.Filter.SetFilter(Flag, '0');
                    Ret := 'filter set';
                end;
            'sf-flag1':
                begin
                    C.Filter.SetFilter(Flag, '1');
                    Ret := 'filter set';
                end;
            'sf-id2to4':
                begin
                    C.Filter.SetFilter(Id, '2..4');
                    Ret := 'filter set';
                end;
            'sf-id3':
                begin
                    C.Filter.SetFilter(Id, '3');
                    Ret := 'filter set';
                end;
            'sf-id1':
                begin
                    C.Filter.SetFilter(Id, '1');
                    Ret := 'filter set';
                end;
            'props':
                Ret := 'flag editable=' + Format(C.FlagCtl.Editable()) + ' visible=' + Format(C.FlagCtl.Visible()) + ' caption=' + C.FlagCtl.Caption() + ' | id editable=' + Format(C.IdCtl.Editable()) + ' visible=' + Format(C.IdCtl.Visible()) + ' caption=' + C.IdCtl.Caption() + ' | txt editable=' + Format(C.TxtCtl.Editable()) + ' visible=' + Format(C.TxtCtl.Visible()) + ' | page editable=' + Format(C.Editable());
        end;
    end;

    local procedure ReopenCI(var C: TestPage "TP CL Card Id"): Text
    var
        Result: Text;
        Ret: Text;
    begin
        if CloseCI(C) then
            Result := 'closed'
        else
            Result := 'close error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        if OpenCI(C) then
            Result += ' | opened ' + ReadCI(C)
        else
            Result += ' | open error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        if GoCI(C, 2, Ret) then
            Result += ' | goto 2 ' + Ret + ' ' + ReadCI(C)
        else
            Result += ' | goto 2 error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        exit(Result);
    end;

    local procedure CallAfterLandI(StartId: Integer; Edit: Boolean; Act: Text; Call: Text): Text
    var
        C: TestPage "TP CL Card Id";
        Result: Text;
        Ret: Text;
    begin
        Seed();
        if Edit then
            C.OpenEdit()
        else
            C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + ReadCI(C);
        case Act of
            'a':
                C.IdThree.Invoke();
        end;
        Result += ' | landed ' + ReadCI(C);
        if Call = 'reopen' then
            Result += ' | ' + ReopenCI(C)
        else begin
            if DoCI(C, Call, Ret) then
                Result += ' | call ' + Ret
            else
                Result += ' | call error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
            Result += ' | then ' + ReadCI(C);
        end;
        if not CloseCI(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    // ---- Calls after a landing: one call on a Card that has landed after an action filtered the row it showed away (the tests Calls_*, at the end).
    [TryFunction]
    local procedure ReadsCN(var C: TestPage "TP CL Card Id"; var Result: Text)
    begin
        Result := 'id=' + C.IdCtl.Value() + ' flag=' + C.FlagCtl.Value() + ' txt=' + C.TxtCtl.Value() + ' id filter=' + C.Filter.GetFilter(Id) + ' flag filter=' + C.Filter.GetFilter(Flag);
    end;

    local procedure ReadCN(var C: TestPage "TP CL Card Id"): Text
    var
        Result: Text;
    begin
        if ReadsCN(C, Result) then
            exit(Result);
        exit('error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure CloseCN(var C: TestPage "TP CL Card Id")
    begin
        C.Close();
    end;

    [TryFunction]
    local procedure OpenCN(var C: TestPage "TP CL Card Id")
    begin
        C.OpenView();
    end;

    [TryFunction]
    local procedure GoCN(var C: TestPage "TP CL Card Id"; KeyId: Integer; var Ret: Text)
    begin
        Ret := Format(C.GoToKey(KeyId));
    end;

    [TryFunction]
    local procedure DoCN(var C: TestPage "TP CL Card Id"; Call: Text; var Ret: Text)
    begin
        case Call of
            'goto1':
                Ret := 'goto ' + Format(C.GoToKey(1));
            'goto2':
                Ret := 'goto ' + Format(C.GoToKey(2));
            'goto3':
                Ret := 'goto ' + Format(C.GoToKey(3));
            'goto4':
                Ret := 'goto ' + Format(C.GoToKey(4));
            'first':
                Ret := 'first ' + Format(C.First());
            'last':
                Ret := 'last ' + Format(C.Last());
            'previous':
                Ret := 'previous ' + Format(C.Previous());
            'next':
                Ret := 'next ' + Format(C.Next());
            'inv-same':
                begin
                    C.IdThree.Invoke();
                    Ret := 'invoked';
                end;
            'inv-nine':
                begin
                    C.IdNine.Invoke();
                    Ret := 'invoked';
                end;
            'inv-range':
                begin
                    C.IdTwoToThree.Invoke();
                    Ret := 'invoked';
                end;
            'sf-flag0':
                begin
                    C.Filter.SetFilter(Flag, '0');
                    Ret := 'filter set';
                end;
            'sf-flag1':
                begin
                    C.Filter.SetFilter(Flag, '1');
                    Ret := 'filter set';
                end;
            'sf-id2to4':
                begin
                    C.Filter.SetFilter(Id, '2..4');
                    Ret := 'filter set';
                end;
            'sf-id3':
                begin
                    C.Filter.SetFilter(Id, '3');
                    Ret := 'filter set';
                end;
            'sf-id1':
                begin
                    C.Filter.SetFilter(Id, '1');
                    Ret := 'filter set';
                end;
            'props':
                Ret := 'flag editable=' + Format(C.FlagCtl.Editable()) + ' visible=' + Format(C.FlagCtl.Visible()) + ' caption=' + C.FlagCtl.Caption() + ' | id editable=' + Format(C.IdCtl.Editable()) + ' visible=' + Format(C.IdCtl.Visible()) + ' caption=' + C.IdCtl.Caption() + ' | txt editable=' + Format(C.TxtCtl.Editable()) + ' visible=' + Format(C.TxtCtl.Visible()) + ' | page editable=' + Format(C.Editable());
        end;
    end;

    local procedure ReopenCN(var C: TestPage "TP CL Card Id"): Text
    var
        Result: Text;
        Ret: Text;
    begin
        if CloseCN(C) then
            Result := 'closed'
        else
            Result := 'close error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        if OpenCN(C) then
            Result += ' | opened ' + ReadCN(C)
        else
            Result += ' | open error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        if GoCN(C, 2, Ret) then
            Result += ' | goto 2 ' + Ret + ' ' + ReadCN(C)
        else
            Result += ' | goto 2 error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        exit(Result);
    end;

    local procedure CallAfterLandN(StartId: Integer; Edit: Boolean; Act: Text; Call: Text): Text
    var
        C: TestPage "TP CL Card Id";
        Result: Text;
        Ret: Text;
    begin
        Seed();
        if Edit then
            C.OpenEdit()
        else
            C.OpenView();
        if StartId > 1 then
            if not C.GoToKey(StartId) then
                exit('goto failed');
        Result := 'start ' + ReadCN(C);
        case Act of
            'a':
                C.IdNine.Invoke();
        end;
        Result += ' | landed ' + ReadCN(C);
        if Call = 'reopen' then
            Result += ' | ' + ReopenCN(C)
        else begin
            if DoCN(C, Call, Ret) then
                Result += ' | call ' + Ret
            else
                Result += ' | call error code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
            Result += ' | then ' + ReadCN(C);
        end;
        if not CloseCN(C) then
            Result += ' | close error: ' + GetLastErrorText();
        exit(Result);
    end;

    [Test]
    procedure Calls_Flag_GoTo_Start1()
    // CLAIM: on the Card that landed on row 2 after SetRange(Flag, true) (opened at row 1), GoToKey to a row inside the filter (2, 4) returns true and moves there, GoToKey to a row outside it (1, 3) returns false and the Card stays on row 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'goto2', CallAfterLandF(1, false, 'a', 'goto2'));
        Note(Observer, 'goto4', CallAfterLandF(1, false, 'a', 'goto4'));
        Note(Observer, 'goto1', CallAfterLandF(1, false, 'a', 'goto1'));
        Note(Observer, 'goto3', CallAfterLandF(1, false, 'a', 'goto3'));
        Observer.Expect('goto2', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call goto <yes> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('goto4', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call goto <yes> | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('goto1', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call goto <no> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('goto3', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call goto <no> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_GoTo_Start4()
    // CLAIM: on the Card that landed on row 4 after SetRange(Flag, true) (opened at row 4), GoToKey to a row inside the filter (2, 4) returns true and moves there, GoToKey to a row outside it (1, 3) returns false and the Card stays on row 4 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'goto2', CallAfterLandF(4, false, 'a', 'goto2'));
        Note(Observer, 'goto4', CallAfterLandF(4, false, 'a', 'goto4'));
        Note(Observer, 'goto1', CallAfterLandF(4, false, 'a', 'goto1'));
        Note(Observer, 'goto3', CallAfterLandF(4, false, 'a', 'goto3'));
        Observer.Expect('goto2', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call goto <yes> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('goto4', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call goto <yes> | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('goto1', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call goto <no> | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('goto3', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call goto <no> | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Id_GoTo_Start1()
    // CLAIM: on the Card that landed on row 3 after SetRange(Id, 3) (opened at row 1), GoToKey(3) returns true and stays, GoToKey to 1, 2 and 4 returns false and the Card stays on 3 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'goto3', CallAfterLandI(1, false, 'a', 'goto3'));
        Note(Observer, 'goto1', CallAfterLandI(1, false, 'a', 'goto1'));
        Note(Observer, 'goto2', CallAfterLandI(1, false, 'a', 'goto2'));
        Note(Observer, 'goto4', CallAfterLandI(1, false, 'a', 'goto4'));
        Observer.Expect('goto3', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call goto <yes> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('goto1', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call goto <no> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('goto2', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call goto <no> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('goto4', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call goto <no> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Id_GoTo_Start4()
    // CLAIM: on the Card that landed on row 3 after SetRange(Id, 3) (opened at row 4), GoToKey(3) returns true and stays, GoToKey to 1, 2 and 4 returns false and the Card stays on 3 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'goto3', CallAfterLandI(4, false, 'a', 'goto3'));
        Note(Observer, 'goto1', CallAfterLandI(4, false, 'a', 'goto1'));
        Note(Observer, 'goto2', CallAfterLandI(4, false, 'a', 'goto2'));
        Note(Observer, 'goto4', CallAfterLandI(4, false, 'a', 'goto4'));
        Observer.Expect('goto3', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call goto <yes> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('goto1', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call goto <no> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('goto2', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call goto <no> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('goto4', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call goto <no> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_GoTo_Start1()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; GoToKey to every row (opened at row 1) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'goto1', CallAfterLandN(1, false, 'a', 'goto1'));
        Note(Observer, 'goto2', CallAfterLandN(1, false, 'a', 'goto2'));
        Note(Observer, 'goto3', CallAfterLandN(1, false, 'a', 'goto3'));
        Note(Observer, 'goto4', CallAfterLandN(1, false, 'a', 'goto4'));
        Observer.Expect('goto1', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('goto2', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('goto3', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('goto4', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_GoTo_Start4()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; GoToKey to every row (opened at row 4) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'goto1', CallAfterLandN(4, false, 'a', 'goto1'));
        Note(Observer, 'goto2', CallAfterLandN(4, false, 'a', 'goto2'));
        Note(Observer, 'goto3', CallAfterLandN(4, false, 'a', 'goto3'));
        Note(Observer, 'goto4', CallAfterLandN(4, false, 'a', 'goto4'));
        Observer.Expect('goto1', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('goto2', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('goto3', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('goto4', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Position_Start1()
    // CLAIM: on the Card that landed on row 2, First moves to row 2 and Last to row 4 (both true), Previous returns false and stays on 2 (the first match) (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'first', CallAfterLandF(1, false, 'a', 'first'));
        Note(Observer, 'last', CallAfterLandF(1, false, 'a', 'last'));
        Note(Observer, 'previous', CallAfterLandF(1, false, 'a', 'previous'));
        Observer.Expect('first', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call first <yes> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('last', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call last <yes> | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('previous', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call previous <no> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Position_Start4()
    // CLAIM: on the Card that landed on row 4, First moves to row 2 and Last to row 4 (both true), Previous returns true and moves from 4 to 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'first', CallAfterLandF(4, false, 'a', 'first'));
        Note(Observer, 'last', CallAfterLandF(4, false, 'a', 'last'));
        Note(Observer, 'previous', CallAfterLandF(4, false, 'a', 'previous'));
        Observer.Expect('first', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call first <yes> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('last', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call last <yes> | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('previous', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call previous <yes> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Id_Position_Start1()
    // CLAIM: on the Card that landed on row 3 after SetRange(Id, 3) (opened at row 1), First and Last return true and stay on 3, Previous returns false and stays on 3 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'first', CallAfterLandI(1, false, 'a', 'first'));
        Note(Observer, 'last', CallAfterLandI(1, false, 'a', 'last'));
        Note(Observer, 'previous', CallAfterLandI(1, false, 'a', 'previous'));
        Observer.Expect('first', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call first <yes> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('last', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call last <yes> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('previous', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call previous <no> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Id_Position_Start4()
    // CLAIM: on the Card that landed on row 3 after SetRange(Id, 3) (opened at row 4), First and Last return true and stay on 3, Previous returns false and stays on 3 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'first', CallAfterLandI(4, false, 'a', 'first'));
        Note(Observer, 'last', CallAfterLandI(4, false, 'a', 'last'));
        Note(Observer, 'previous', CallAfterLandI(4, false, 'a', 'previous'));
        Observer.Expect('first', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call first <yes> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('last', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call last <yes> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Expect('previous', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | call previous <no> | then id=3 flag=<no> txt=Gamma id filter=3 flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Position_Start1()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; First, Last and Previous (opened at row 1) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'first', CallAfterLandN(1, false, 'a', 'first'));
        Note(Observer, 'last', CallAfterLandN(1, false, 'a', 'last'));
        Note(Observer, 'previous', CallAfterLandN(1, false, 'a', 'previous'));
        Observer.Expect('first', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('last', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('previous', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Position_Start4()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; First, Last and Previous (opened at row 4) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'first', CallAfterLandN(4, false, 'a', 'first'));
        Note(Observer, 'last', CallAfterLandN(4, false, 'a', 'last'));
        Note(Observer, 'previous', CallAfterLandN(4, false, 'a', 'previous'));
        Observer.Expect('first', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('last', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('previous', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Invoke_Start1()
    // CLAIM: on the Card that landed on row 2, a second Invoke of SetRange(Flag, true) and of the action with CurrPage.Update(false) stay on row 2, the action with FindFirst lands on 2, the one with FindLast on 4, and the Modify of Txt shows M on row 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'inv-same', CallAfterLandF(1, false, 'a', 'inv-same'));
        Note(Observer, 'inv-first', CallAfterLandF(1, false, 'a', 'inv-first'));
        Note(Observer, 'inv-last', CallAfterLandF(1, false, 'a', 'inv-last'));
        Note(Observer, 'inv-update', CallAfterLandF(1, false, 'a', 'inv-update'));
        Note(Observer, 'inv-modtxt', CallAfterLandF(1, false, 'a', 'inv-modtxt'));
        Observer.Expect('inv-same', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call invoked | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('inv-first', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call invoked | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('inv-last', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call invoked | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('inv-update', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call invoked | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('inv-modtxt', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call invoked | then id=2 flag=<yes> txt=M id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Invoke_Start4()
    // CLAIM: on the Card that landed on row 4, a second Invoke of SetRange(Flag, true) and of the action with CurrPage.Update(false) stay on row 4, the action with FindFirst lands on 2, the one with FindLast on 4, and the Modify of Txt shows M on row 4 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'inv-same', CallAfterLandF(4, false, 'a', 'inv-same'));
        Note(Observer, 'inv-first', CallAfterLandF(4, false, 'a', 'inv-first'));
        Note(Observer, 'inv-last', CallAfterLandF(4, false, 'a', 'inv-last'));
        Note(Observer, 'inv-update', CallAfterLandF(4, false, 'a', 'inv-update'));
        Note(Observer, 'inv-modtxt', CallAfterLandF(4, false, 'a', 'inv-modtxt'));
        Observer.Expect('inv-same', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call invoked | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('inv-first', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call invoked | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('inv-last', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call invoked | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('inv-update', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call invoked | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Expect('inv-modtxt', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call invoked | then id=4 flag=<yes> txt=M id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Invoke_Start1()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; Invoke of an action of the page (opened at row 1) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'inv-same', CallAfterLandN(1, false, 'a', 'inv-same'));
        Note(Observer, 'inv-nine', CallAfterLandN(1, false, 'a', 'inv-nine'));
        Note(Observer, 'inv-range', CallAfterLandN(1, false, 'a', 'inv-range'));
        Observer.Expect('inv-same', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('inv-nine', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('inv-range', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Invoke_Start4()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; Invoke of an action of the page (opened at row 4) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'inv-same', CallAfterLandN(4, false, 'a', 'inv-same'));
        Note(Observer, 'inv-nine', CallAfterLandN(4, false, 'a', 'inv-nine'));
        Note(Observer, 'inv-range', CallAfterLandN(4, false, 'a', 'inv-range'));
        Observer.Expect('inv-same', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('inv-nine', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('inv-range', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Filter_Start1()
    // CLAIM: on the Card that landed on row 2, Filter.SetFilter(Flag, '0') shows row 1 and (Flag, '1') row 2 from either start row, Id '2..4' next to the Flag filter shows row 2 and Id '3' (no row passes both) shows empty field values with the filter text 3 and no error (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'sf-flag0', CallAfterLandF(1, false, 'a', 'sf-flag0'));
        Note(Observer, 'sf-flag1', CallAfterLandF(1, false, 'a', 'sf-flag1'));
        Note(Observer, 'sf-id2to4', CallAfterLandF(1, false, 'a', 'sf-id2to4'));
        Note(Observer, 'sf-id3', CallAfterLandF(1, false, 'a', 'sf-id3'));
        Observer.Expect('sf-flag0', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call filter set | then id=1 flag=<no> txt=Alpha one id filter= flag filter=0');
        Observer.Expect('sf-flag1', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call filter set | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('sf-id2to4', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call filter set | then id=2 flag=<yes> txt=Beta two id filter=2..4 flag filter=1');
        Observer.Expect('sf-id3', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call filter set | then id= flag= txt= id filter=3 flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Filter_Start4()
    // CLAIM: on the Card that landed on row 4, Filter.SetFilter(Flag, '0') shows row 1 and (Flag, '1') row 2 from either start row, Id '2..4' next to the Flag filter shows row 2 and Id '3' (no row passes both) shows empty field values with the filter text 3 and no error (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'sf-flag0', CallAfterLandF(4, false, 'a', 'sf-flag0'));
        Note(Observer, 'sf-flag1', CallAfterLandF(4, false, 'a', 'sf-flag1'));
        Note(Observer, 'sf-id2to4', CallAfterLandF(4, false, 'a', 'sf-id2to4'));
        Note(Observer, 'sf-id3', CallAfterLandF(4, false, 'a', 'sf-id3'));
        Observer.Expect('sf-flag0', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call filter set | then id=1 flag=<no> txt=Alpha one id filter= flag filter=0');
        Observer.Expect('sf-flag1', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call filter set | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Expect('sf-id2to4', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call filter set | then id=2 flag=<yes> txt=Beta two id filter=2..4 flag filter=1');
        Observer.Expect('sf-id3', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call filter set | then id= flag= txt= id filter=3 flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Filter_Start1()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; Filter.SetFilter on Id and on Flag (opened at row 1) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'sf-id2to4', CallAfterLandN(1, false, 'a', 'sf-id2to4'));
        Note(Observer, 'sf-id3', CallAfterLandN(1, false, 'a', 'sf-id3'));
        Note(Observer, 'sf-flag0', CallAfterLandN(1, false, 'a', 'sf-flag0'));
        Note(Observer, 'sf-flag1', CallAfterLandN(1, false, 'a', 'sf-flag1'));
        Observer.Expect('sf-id2to4', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('sf-id3', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('sf-flag0', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('sf-flag1', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Filter_Start4()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; Filter.SetFilter on Id and on Flag (opened at row 4) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'sf-id2to4', CallAfterLandN(4, false, 'a', 'sf-id2to4'));
        Note(Observer, 'sf-id3', CallAfterLandN(4, false, 'a', 'sf-id3'));
        Note(Observer, 'sf-flag0', CallAfterLandN(4, false, 'a', 'sf-flag0'));
        Note(Observer, 'sf-flag1', CallAfterLandN(4, false, 'a', 'sf-flag1'));
        Observer.Expect('sf-id2to4', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('sf-id3', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('sf-flag0', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Expect('sf-flag1', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Props_Start1()
    // CLAIM: on the Card that landed on row 2 after OpenView, Editable() of the controls Flag, Id and Txt and of the page is false, Visible() is true and the captions are Flag and Id, from either start row (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'props', CallAfterLandF(1, false, 'a', 'props'));
        Observer.Expect('props', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call flag editable=<no> visible=<yes> caption=Flag | id editable=<no> visible=<yes> caption=Id | txt editable=<no> visible=<yes> | page editable=<no> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Props_Start4()
    // CLAIM: on the Card that landed on row 4 after OpenView, Editable() of the controls Flag, Id and Txt and of the page is false, Visible() is true and the captions are Flag and Id, from either start row (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'props', CallAfterLandF(4, false, 'a', 'props'));
        Observer.Expect('props', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call flag editable=<no> visible=<yes> caption=Flag | id editable=<no> visible=<yes> caption=Id | txt editable=<no> visible=<yes> | page editable=<no> | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Props_Start1()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; Editable(), Visible() and Caption() of a control and Editable() of the page (opened at row 1) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'props', CallAfterLandN(1, false, 'a', 'props'));
        Observer.Expect('props', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Props_Start4()
    // CLAIM: when the action SetRange(Id, 9) matches no row the Card closes; Editable(), Visible() and Caption() of a control and Editable() of the page (opened at row 4) then raises TestPageNotOpened (The TestPage is not open.), as do the field reads and the Close that follows (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'props', CallAfterLandN(4, false, 'a', 'props'));
        Observer.Expect('props', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | call error code=TestPageNotOpened text=The TestPage is not open. | then error: The TestPage is not open. | close error: The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_PropsEdit_Start1()
    // CLAIM: on the Card that landed on row 2 after OpenEdit, Editable() of the controls and of the page is true, Visible() true and the captions as with OpenView, from either start row (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'props', CallAfterLandF(1, true, 'a', 'props'));
        Observer.Expect('props', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | call flag editable=<yes> visible=<yes> caption=Flag | id editable=<yes> visible=<yes> caption=Id | txt editable=<yes> visible=<yes> | page editable=<yes> | then id=2 flag=<yes> txt=Beta two id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_PropsEdit_Start4()
    // CLAIM: on the Card that landed on row 4 after OpenEdit, Editable() of the controls and of the page is true, Visible() true and the captions as with OpenView, from either start row (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'props', CallAfterLandF(4, true, 'a', 'props'));
        Observer.Expect('props', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | call flag editable=<yes> visible=<yes> caption=Flag | id editable=<yes> visible=<yes> caption=Id | txt editable=<yes> visible=<yes> | page editable=<yes> | then id=4 flag=<yes> txt=Delta id filter= flag filter=1');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Reopen_Start1()
    // CLAIM: after the Card landed on row 2, Close then OpenView on the same TestPage variable opens on row 1 with no filter text, and GoToKey(2) returns true and shows row 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'reopen', CallAfterLandF(1, false, 'a', 'reopen'));
        Observer.Expect('reopen', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=2 flag=<yes> txt=Beta two id filter= flag filter=1 | closed | opened id=1 flag=<no> txt=Alpha one id filter= flag filter= | goto 2 <yes> id=2 flag=<yes> txt=Beta two id filter= flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Flag_Reopen_Start4()
    // CLAIM: after the Card landed on row 4, Close then OpenView on the same TestPage variable opens on row 1 with no filter text, and GoToKey(2) returns true and shows row 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'reopen', CallAfterLandF(4, false, 'a', 'reopen'));
        Observer.Expect('reopen', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=4 flag=<yes> txt=Delta id filter= flag filter=1 | closed | opened id=1 flag=<no> txt=Alpha one id filter= flag filter= | goto 2 <yes> id=2 flag=<yes> txt=Beta two id filter= flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Id_Reopen_Start1()
    // CLAIM: after the Card landed on row 3 after SetRange(Id, 3) (opened at row 1), Close then OpenView on the same variable opens on row 1 with no filter text, and GoToKey(2) shows row 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'reopen', CallAfterLandI(1, false, 'a', 'reopen'));
        Observer.Expect('reopen', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | closed | opened id=1 flag=<no> txt=Alpha one id filter= flag filter= | goto 2 <yes> id=2 flag=<yes> txt=Beta two id filter= flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_Id_Reopen_Start4()
    // CLAIM: after the Card landed on row 3 after SetRange(Id, 3) (opened at row 4), Close then OpenView on the same variable opens on row 1 with no filter text, and GoToKey(2) shows row 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'reopen', CallAfterLandI(4, false, 'a', 'reopen'));
        Observer.Expect('reopen', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed id=3 flag=<no> txt=Gamma id filter=3 flag filter= | closed | opened id=1 flag=<no> txt=Alpha one id filter= flag filter= | goto 2 <yes> id=2 flag=<yes> txt=Beta two id filter= flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Reopen_Start1()
    // CLAIM: after the action SetRange(Id, 9) closed the Card (opened at row 1), Close raises TestPageNotOpened, OpenView on the same variable opens on row 1 with no filter text and GoToKey(2) shows row 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'reopen', CallAfterLandN(1, false, 'a', 'reopen'));
        Observer.Expect('reopen', 'start id=1 flag=<no> txt=Alpha one id filter= flag filter= | landed error: The TestPage is not open. | close error code=TestPageNotOpened text=The TestPage is not open. | opened id=1 flag=<no> txt=Alpha one id filter= flag filter= | goto 2 <yes> id=2 flag=<yes> txt=Beta two id filter= flag filter=');
        Observer.Verify();
    end;

    [Test]
    procedure Calls_IdNone_Reopen_Start4()
    // CLAIM: after the action SetRange(Id, 9) closed the Card (opened at row 4), Close raises TestPageNotOpened, OpenView on the same variable opens on row 1 with no filter text and GoToKey(2) shows row 2 (header fact 7).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Note(Observer, 'reopen', CallAfterLandN(4, false, 'a', 'reopen'));
        Observer.Expect('reopen', 'start id=4 flag=<yes> txt=Delta id filter= flag filter= | landed error: The TestPage is not open. | close error code=TestPageNotOpened text=The TestPage is not open. | opened id=1 flag=<no> txt=Alpha one id filter= flag filter= | goto 2 <yes> id=2 flag=<yes> txt=Beta two id filter= flag filter=');
        Observer.Verify();
    end;
}

// The Card of the Integer end view: the actions set a range on Id instead of Flag (the bare SetRange(Id, 3) of HandedFilterPageFacts.al, one that
// matches no row and one more range). Used by the tests Calls_Id_* and Calls_IdNone_*.
page 62264 "TP CL Card Id"
{
    PageType = Card;
    SourceTable = "TP CL Row";
    ApplicationArea = All;
    Caption = 'TP CL Card Id';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(IdThree)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Id, 3);
                end;
            }
            action(IdNine)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Id, 9);
                end;
            }
            action(IdTwoToThree)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Id, 2, 3);
                end;
            }
        }
    }
}
