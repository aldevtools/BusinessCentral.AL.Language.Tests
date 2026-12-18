// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-getfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 93060-93066 (TP Handed Row, TP Handed Kind, TP Handed List, TP Handed Card,
//   TP Handed Temp List, TP Handed Spec, TP Handed Source Tests)
// Probe: from al-runner issue 10498 and the review of its pull request: TestPage.Filter.GetFilter, by where the filter on the page comes from, by
//   field type and by filter form. Companion of the Handed_* tests of TempListOffPageBooleanFilter.al.
// Area: a table of nine fields (Integer, Boolean x2, Option, Enum, Decimal, Date, Code, Text) and a List, a Card and a temporary List over it.
//   Sources of the filter: the record handed to Page.Run, SetTableView on a page variable, OnOpenPage, an action, TestPage.Filter.SetFilter.
//   Forms: one value, a..b, <>a, a|b (the *_Matrix_* tests read one type per observation: rec = Rec.GetFilter of the filtered record, start / end /
//   act = Rec.GetFilter of the page's own Rec at the start and end of OnOpenPage and in the action, page = TestPage.Filter.GetFilter). Also:
//   OnOpenPage over a handed filter and without one (Page.Run, OpenView, OpenEdit), actions, Trap / Run / Close / OpenView on one TestPage
//   variable, a Card, a temporary list (handed database and temporary records), TestPage.SetFilter texts on the Boolean, the steps of several
//   TestPage.SetFilter calls on one page, handed filter groups 2 to 4, and the session language 1031.
// Facts (BC 29.0 measured locally, 27.5 and 28.5 by the corpus CI):
//   1. A filter the page got from a record (handed, SetTableView, OnOpenPage, action; List, Card, temporary List; filter group 0, 2, 3 or 4) reads
//      through TestPage.Filter.GetFilter, for ONE token (a value, a..b, <>a) on a Boolean, Option or Enum field, as the stored number: Boolean 1 or 0,
//      Option its index, Enum its ordinal value (10, 10..20, <>10). An OR of tokens (No|Yes, Quote|Order, Alpha|Beta) reads as Rec.GetFilter reads it.
//      Integer, Decimal, Date, Code and Text read as Rec.GetFilter reads them in every form. The same text is read for every source and page type.
//   2. What OnOpenPage or an action leaves in Rec is what the page shows: the last filter on the field wins, Rec.SetRange(field) and Rec.Reset clear
//      it, a filter on another field stays. Rec.GetFilter inside the page reads Yes / No where TestPage.Filter.GetFilter reads 1 / 0.
//   3. The number does not depend on the session language: under GlobalLanguage 1031 Rec.GetFilter reads Ja and the page reads 1.
//   4. TestPage.Filter.SetFilter on a field that has no filter yet: a value reads as Rec.GetFilter reads it (Yes, Order, Alpha: the Boolean
//      accepts Yes, 1, No and 0; true, false, yes, TRUE and =1 are not applied, with no error); an OR reads as Rec.GetFilter reads it; a range or <>
//      on a Boolean, Option or Enum field reads as the number. The filters of the other fields stay as they were read before.
//   5. A TestPage.Filter.SetFilter that replaces a filter the field has (also with the same text), or that adds a <> or a range on a Boolean,
//      Option or Enum field, makes EVERY filter of the page read as in 1 (Yes becomes 1, Order becomes 1, Beta becomes 20); a clear (empty text) and
//      a fresh range on an Integer or Decimal field do not. This holds on a List, a Card and a temporary List, with and without a handed filter.
//   6. After P.Close() the same TestPage variable reads no filter after OpenView, OpenEdit, Page.Run without a record, or Page.Run with another
//      record: no filter of an earlier open or of a TestPage.SetFilter is kept.
//   Not kept: a handed filter in filter group 1. After Page.Run with it every Record variable of the table in the session carries that filter (Reset
//   does not clear it), so later tests of the codeunit find rows missing.
//   Decimal and Date texts are the session's own formats (Format of the value), written <f1> and <f2> in the observations; Boolean words are the
//   session language's, written <yes> and <no>. The numbers (1, 0, Option index, Enum value) are the same in every language.
// local object: the pages and the Spec codeunit are the shape the test checks (a page that sets filters from OnOpenPage and from actions under the
//   test's control).
// Observation form: every test ends in Verify(); the values are what BC produced.
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 93060 "TP Handed Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
        field(3; Shown; Boolean) { }
        field(4; Opt; Option)
        {
            OptionMembers = Quote,"Order";
        }
        field(5; Kind; Enum "TP Handed Kind") { }
        field(6; Amount; Decimal) { }
        field(7; Due; Date) { }
        field(8; Tag; Code[10]) { }
        field(9; Txt; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

enum 93061 "TP Handed Kind"
{
    Extensible = true;

    value(0; None) { }
    value(10; Alpha) { }
    value(20; Beta) { }
    value(30; Gamma) { }
}

page 93062 "TP Handed List"
{
    PageType = List;
    SourceTable = "TP Handed Row";
    ApplicationArea = All;
    Caption = 'TP Handed List';
    Editable = false;


    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
                field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
                field(DueCtl; Rec.Due) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ApplySpec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Apply(Rec);
                    Spec.Snap('action', Rec);
                end;
            }
            action(ApplySpecUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Apply(Rec);
                    Spec.Snap('action', Rec);
                    CurrPage.Update(false);
                end;
            }
            action(FlagTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    Spec.Snap('action', Rec);
                end;
            }
            action(FlagFilterTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter(Flag, '%1', true);
                    Spec.Snap('action', Rec);
                end;
            }
            action(FlagFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, false);
                    Spec.Snap('action', Rec);
                end;
            }
            action(ReadOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Snap('action', Rec);
                end;
            }
        }
    }

    var
        Spec: Codeunit "TP Handed Spec";

    trigger OnOpenPage()
    begin
        Spec.Snap('start', Rec);
        Spec.OnOpen(Rec);
        Spec.Snap('end', Rec);
    end;
}

page 93063 "TP Handed Card"
{
    PageType = Card;
    SourceTable = "TP Handed Row";
    ApplicationArea = All;
    Caption = 'TP Handed Card';


    layout
    {
        area(Content)
        {
            group(General)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
                field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
                field(DueCtl; Rec.Due) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ApplySpec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Apply(Rec);
                    Spec.Snap('action', Rec);
                end;
            }
            action(ApplySpecUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Apply(Rec);
                    Spec.Snap('action', Rec);
                    CurrPage.Update(false);
                end;
            }
            action(FlagTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    Spec.Snap('action', Rec);
                end;
            }
            action(FlagFilterTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter(Flag, '%1', true);
                    Spec.Snap('action', Rec);
                end;
            }
            action(FlagFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, false);
                    Spec.Snap('action', Rec);
                end;
            }
            action(ReadOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Snap('action', Rec);
                end;
            }
        }
    }

    var
        Spec: Codeunit "TP Handed Spec";

    trigger OnOpenPage()
    begin
        Spec.Snap('start', Rec);
        Spec.OnOpen(Rec);
        Spec.Snap('end', Rec);
    end;
}

page 93064 "TP Handed Temp List"
{
    PageType = List;
    SourceTable = "TP Handed Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    Caption = 'TP Handed Temp List';
    Editable = false;


    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(FlagCtl; Rec.Flag) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(OptCtl; Rec.Opt) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
                field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
                field(DueCtl; Rec.Due) { ApplicationArea = All; }
                field(TagCtl; Rec.Tag) { ApplicationArea = All; }
                field(TxtCtl; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ApplySpec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Apply(Rec);
                    Spec.Snap('action', Rec);
                end;
            }
            action(ApplySpecUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Apply(Rec);
                    Spec.Snap('action', Rec);
                    CurrPage.Update(false);
                end;
            }
            action(FlagTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, true);
                    Spec.Snap('action', Rec);
                end;
            }
            action(FlagFilterTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter(Flag, '%1', true);
                    Spec.Snap('action', Rec);
                end;
            }
            action(FlagFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(Flag, false);
                    Spec.Snap('action', Rec);
                end;
            }
            action(ReadOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Spec.Snap('action', Rec);
                end;
            }
        }
    }

    var
        Spec: Codeunit "TP Handed Spec";

    trigger OnOpenPage()
    begin
        Spec.Snap('start', Rec);
        Spec.OnOpen(Rec);
        Spec.Snap('end', Rec);
    end;
}

// Carries what the test wants a page to do (the pages call it from OnOpenPage and from their actions) and what the page's own Rec
// held at that point. SingleInstance: the page and the test codeunit share the state.
codeunit 93065 "TP Handed Spec"
{
    SingleInstance = true;

    var
        SpecFieldNo: Integer;
        SpecForm: Text;
        SpecValue1: Variant;
        SpecValue2: Variant;
        OpenMode: Text;
        Snapped: Dictionary of [Text, Text];

    procedure Reset()
    begin
        Clear(SpecFieldNo);
        Clear(SpecForm);
        Clear(SpecValue1);
        Clear(SpecValue2);
        Clear(OpenMode);
        Clear(Snapped);
    end;

    procedure ClearSnaps()
    begin
        Clear(Snapped);
    end;

    procedure Define(NewFieldNo: Integer; NewForm: Text; NewValue1: Variant; NewValue2: Variant)
    begin
        SpecFieldNo := NewFieldNo;
        SpecForm := NewForm;
        SpecValue1 := NewValue1;
        SpecValue2 := NewValue2;
    end;

    procedure SetOpenMode(NewMode: Text)
    begin
        OpenMode := NewMode;
    end;

    // The filter the spec describes, set the typed way (FieldRef.SetRange / SetFilter with %1 values).
    procedure Apply(var Row: Record "TP Handed Row")
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(SpecFieldNo);
        case SpecForm of
            'eq':
                FldRef.SetRange(SpecValue1);
            'range':
                FldRef.SetRange(SpecValue1, SpecValue2);
            'ne':
                FldRef.SetFilter('<>%1', SpecValue1);
            'or':
                FldRef.SetFilter('%1|%2', SpecValue1, SpecValue2);
        end;
        RecRef.SetTable(Row);
    end;

    // The text a TestPage SetFilter gets for the spec: the values as Format writes them.
    procedure SpecText(): Text
    begin
        case SpecForm of
            'eq':
                exit(Format(SpecValue1));
            'range':
                exit(Format(SpecValue1) + '..' + Format(SpecValue2));
            'ne':
                exit('<>' + Format(SpecValue1));
            'or':
                exit(Format(SpecValue1) + '|' + Format(SpecValue2));
        end;
    end;

    procedure FilterOf(var Row: Record "TP Handed Row"; No: Integer): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Row);
        exit(RecRef.Field(No).GetFilter());
    end;

    // What OnOpenPage does after the page got its record.
    procedure OnOpen(var Row: Record "TP Handed Row")
    begin
        case OpenMode of
            'apply':
                Apply(Row);
            'flag-range-true':
                Row.SetRange(Flag, true);
            'flag-range-false':
                Row.SetRange(Flag, false);
            'flag-filter-true':
                Row.SetFilter(Flag, '%1', true);
            'shown-range-true':
                Row.SetRange(Shown, true);
            'flag-cleared':
                Row.SetRange(Flag);
            'reset':
                Row.Reset();
        end;
    end;

    // What the page's own Rec reads through Rec.GetFilter, for every field, under a name ('start', 'end', 'action').
    procedure Snap(Where: Text; var Row: Record "TP Handed Row")
    var
        No: Integer;
    begin
        for No := 1 to 9 do
            Snapped.Set(Where + Format(No), FilterOf(Row, No));
    end;

    procedure SnappedAt(Where: Text; No: Integer): Text
    var
        Value: Text;
    begin
        if Snapped.Get(Where + Format(No), Value) then
            exit(Value);
        exit('<no snap>');
    end;

    procedure SnappedAll(Where: Text): Text
    var
        No: Integer;
        Result: Text;
    begin
        for No := 1 to 9 do
            if Snapped.ContainsKey(Where + Format(No)) then
                if Snapped.Get(Where + Format(No)) <> '' then
                    Result += ' ' + Format(No) + '=' + Snapped.Get(Where + Format(No));
        if Result = '' then
            exit('-');
        exit(DelChr(Result, '<', ' '));
    end;
}

codeunit 93066 "TP Handed Source Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Spec: Codeunit "TP Handed Spec";

    local procedure Initialize()
    var
        Row: Record "TP Handed Row";
    begin
        Row.DeleteAll();
        Spec.Reset();
        ClearLastError();
        AddRow(1, false, false, Row.Opt::Quote, "TP Handed Kind"::Alpha, 1.5, DMY2Date(5, 1, 2026), 'A1', 'Alpha one');
        AddRow(2, true, false, Row.Opt::"Order", "TP Handed Kind"::Beta, 2.25, DMY2Date(15, 1, 2026), 'B2', 'Beta two');
        AddRow(3, false, true, Row.Opt::Quote, "TP Handed Kind"::Gamma, 10.75, DMY2Date(10, 2, 2026), 'C3', 'Gamma');
        AddRow(4, true, true, Row.Opt::"Order", "TP Handed Kind"::Alpha, 1234.5, DMY2Date(20, 3, 2026), 'D4', 'Delta');
    end;

    local procedure AddRow(NewId: Integer; NewFlag: Boolean; NewShown: Boolean; NewOpt: Option; NewKind: Enum "TP Handed Kind"; NewAmount: Decimal; NewDue: Date; NewTag: Code[10]; NewTxt: Text[30])
    var
        Row: Record "TP Handed Row";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Flag := NewFlag;
        Row.Shown := NewShown;
        Row.Opt := NewOpt;
        Row.Kind := NewKind;
        Row.Amount := NewAmount;
        Row.Due := NewDue;
        Row.Tag := NewTag;
        Row.Txt := NewTxt;
        Row.Insert();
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

    local procedure Add(var Result: Text; FieldName: Text; Value: Text)
    begin
        if Value <> '' then
            Result += ' ' + FieldName + '=' + Value;
    end;


    local procedure ReadList(var P: TestPage "TP Handed List"; No: Integer): Text
    begin
        case No of
            1:
                exit(P.Filter.GetFilter(Id));
            2:
                exit(P.Filter.GetFilter(Flag));
            3:
                exit(P.Filter.GetFilter(Shown));
            4:
                exit(P.Filter.GetFilter(Opt));
            5:
                exit(P.Filter.GetFilter(Kind));
            6:
                exit(P.Filter.GetFilter(Amount));
            7:
                exit(P.Filter.GetFilter(Due));
            8:
                exit(P.Filter.GetFilter(Tag));
            9:
                exit(P.Filter.GetFilter(Txt));
        end;
    end;

    local procedure SetList(var P: TestPage "TP Handed List"; No: Integer; Txt: Text)
    begin
        case No of
            1:
                P.Filter.SetFilter(Id, Txt);
            2:
                P.Filter.SetFilter(Flag, Txt);
            3:
                P.Filter.SetFilter(Shown, Txt);
            4:
                P.Filter.SetFilter(Opt, Txt);
            5:
                P.Filter.SetFilter(Kind, Txt);
            6:
                P.Filter.SetFilter(Amount, Txt);
            7:
                P.Filter.SetFilter(Due, Txt);
            8:
                P.Filter.SetFilter(Tag, Txt);
            9:
                P.Filter.SetFilter(Txt, Txt);
        end;
    end;

    local procedure AllList(var P: TestPage "TP Handed List"): Text
    var
        Result: Text;
    begin
        Add(Result, 'Id', P.Filter.GetFilter(Id));
        Add(Result, 'Flag', P.Filter.GetFilter(Flag));
        Add(Result, 'Shown', P.Filter.GetFilter(Shown));
        Add(Result, 'Opt', P.Filter.GetFilter(Opt));
        Add(Result, 'Kind', P.Filter.GetFilter(Kind));
        Add(Result, 'Amount', P.Filter.GetFilter(Amount));
        Add(Result, 'Due', P.Filter.GetFilter(Due));
        Add(Result, 'Tag', P.Filter.GetFilter(Tag));
        Add(Result, 'Txt', P.Filter.GetFilter(Txt));
        if Result = '' then
            exit('-');
        exit(DelChr(Result, '<', ' '));
    end;

    local procedure WalkList(var P: TestPage "TP Handed List"): Text
    var
        Ids: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Ids += P.IdCtl.Value() + ',';
        until not P.Next();
        exit(Ids);
    end;

    local procedure ReadCard(var P: TestPage "TP Handed Card"; No: Integer): Text
    begin
        case No of
            1:
                exit(P.Filter.GetFilter(Id));
            2:
                exit(P.Filter.GetFilter(Flag));
            3:
                exit(P.Filter.GetFilter(Shown));
            4:
                exit(P.Filter.GetFilter(Opt));
            5:
                exit(P.Filter.GetFilter(Kind));
            6:
                exit(P.Filter.GetFilter(Amount));
            7:
                exit(P.Filter.GetFilter(Due));
            8:
                exit(P.Filter.GetFilter(Tag));
            9:
                exit(P.Filter.GetFilter(Txt));
        end;
    end;

    local procedure SetCard(var P: TestPage "TP Handed Card"; No: Integer; Txt: Text)
    begin
        case No of
            1:
                P.Filter.SetFilter(Id, Txt);
            2:
                P.Filter.SetFilter(Flag, Txt);
            3:
                P.Filter.SetFilter(Shown, Txt);
            4:
                P.Filter.SetFilter(Opt, Txt);
            5:
                P.Filter.SetFilter(Kind, Txt);
            6:
                P.Filter.SetFilter(Amount, Txt);
            7:
                P.Filter.SetFilter(Due, Txt);
            8:
                P.Filter.SetFilter(Tag, Txt);
            9:
                P.Filter.SetFilter(Txt, Txt);
        end;
    end;

    local procedure AllCard(var P: TestPage "TP Handed Card"): Text
    var
        Result: Text;
    begin
        Add(Result, 'Id', P.Filter.GetFilter(Id));
        Add(Result, 'Flag', P.Filter.GetFilter(Flag));
        Add(Result, 'Shown', P.Filter.GetFilter(Shown));
        Add(Result, 'Opt', P.Filter.GetFilter(Opt));
        Add(Result, 'Kind', P.Filter.GetFilter(Kind));
        Add(Result, 'Amount', P.Filter.GetFilter(Amount));
        Add(Result, 'Due', P.Filter.GetFilter(Due));
        Add(Result, 'Tag', P.Filter.GetFilter(Tag));
        Add(Result, 'Txt', P.Filter.GetFilter(Txt));
        if Result = '' then
            exit('-');
        exit(DelChr(Result, '<', ' '));
    end;

    local procedure ReadTemp(var P: TestPage "TP Handed Temp List"; No: Integer): Text
    begin
        case No of
            1:
                exit(P.Filter.GetFilter(Id));
            2:
                exit(P.Filter.GetFilter(Flag));
            3:
                exit(P.Filter.GetFilter(Shown));
            4:
                exit(P.Filter.GetFilter(Opt));
            5:
                exit(P.Filter.GetFilter(Kind));
            6:
                exit(P.Filter.GetFilter(Amount));
            7:
                exit(P.Filter.GetFilter(Due));
            8:
                exit(P.Filter.GetFilter(Tag));
            9:
                exit(P.Filter.GetFilter(Txt));
        end;
    end;

    local procedure SetTemp(var P: TestPage "TP Handed Temp List"; No: Integer; Txt: Text)
    begin
        case No of
            1:
                P.Filter.SetFilter(Id, Txt);
            2:
                P.Filter.SetFilter(Flag, Txt);
            3:
                P.Filter.SetFilter(Shown, Txt);
            4:
                P.Filter.SetFilter(Opt, Txt);
            5:
                P.Filter.SetFilter(Kind, Txt);
            6:
                P.Filter.SetFilter(Amount, Txt);
            7:
                P.Filter.SetFilter(Due, Txt);
            8:
                P.Filter.SetFilter(Tag, Txt);
            9:
                P.Filter.SetFilter(Txt, Txt);
        end;
    end;

    local procedure AllTemp(var P: TestPage "TP Handed Temp List"): Text
    var
        Result: Text;
    begin
        Add(Result, 'Id', P.Filter.GetFilter(Id));
        Add(Result, 'Flag', P.Filter.GetFilter(Flag));
        Add(Result, 'Shown', P.Filter.GetFilter(Shown));
        Add(Result, 'Opt', P.Filter.GetFilter(Opt));
        Add(Result, 'Kind', P.Filter.GetFilter(Kind));
        Add(Result, 'Amount', P.Filter.GetFilter(Amount));
        Add(Result, 'Due', P.Filter.GetFilter(Due));
        Add(Result, 'Tag', P.Filter.GetFilter(Tag));
        Add(Result, 'Txt', P.Filter.GetFilter(Txt));
        if Result = '' then
            exit('-');
        exit(DelChr(Result, '<', ' '));
    end;

    local procedure WalkTemp(var P: TestPage "TP Handed Temp List"): Text
    var
        Ids: Text;
    begin
        if not P.First() then
            exit('none');
        repeat
            Ids += P.IdCtl.Value() + ',';
        until not P.Next();
        exit(Ids);
    end;


    local procedure TypeName(No: Integer): Text
    begin
        case No of
            1:
                exit('Integer');
            2:
                exit('Boolean');
            4:
                exit('Option');
            5:
                exit('Enum');
            6:
                exit('Decimal');
            7:
                exit('Date');
            8:
                exit('Code');
            9:
                exit('Text');
        end;
    end;

    // Two values per field type, the first below the second, both among the seeded rows.
    local procedure Pair(No: Integer; var Value1: Variant; var Value2: Variant)
    var
        Row: Record "TP Handed Row";
        KindValue: Enum "TP Handed Kind";
        TagValue: Code[10];
    begin
        case No of
            1:
                begin
                    Value1 := 2;
                    Value2 := 4;
                end;
            2:
                begin
                    Value1 := false;
                    Value2 := true;
                end;
            4:
                begin
                    Value1 := Row.Opt::Quote;
                    Value2 := Row.Opt::"Order";
                end;
            5:
                begin
                    KindValue := KindValue::Alpha;
                    Value1 := KindValue;
                    KindValue := KindValue::Beta;
                    Value2 := KindValue;
                end;
            6:
                begin
                    Value1 := 2.25;
                    Value2 := 10.75;
                end;
            7:
                begin
                    Value1 := DMY2Date(15, 1, 2026);
                    Value2 := DMY2Date(10, 2, 2026);
                end;
            8:
                begin
                    TagValue := 'B2';
                    Value1 := TagValue;
                    TagValue := 'C3';
                    Value2 := TagValue;
                end;
            9:
                begin
                    Value1 := 'Beta two';
                    Value2 := 'Gamma';
                end;
        end;
    end;

    // One cell of the matrix: the filter of one field type in one form, brought to the list page by one source, read back through
    // TestPage.Filter.GetFilter. rec = Rec.GetFilter of the record the spec filtered; start / end / act = Rec.GetFilter of the
    // page's own Rec at the start and the end of OnOpenPage and inside the action.
    local procedure Cell(Source: Text; No: Integer; Form: Text): Text
    var
        Row: Record "TP Handed Row";
        ListPage: Page "TP Handed List";
        P: TestPage "TP Handed List";
        Value1: Variant;
        Value2: Variant;
        Result: Text;
    begin
        Pair(No, Value1, Value2);
        Spec.ClearSnaps();
        Spec.Define(No, Form, Value1, Value2);
        Spec.Apply(Row);
        Result := 'rec=' + Spec.FilterOf(Row, No);
        case Source of
            'handed':
                begin
                    P.Trap();
                    Page.Run(Page::"TP Handed List", Row);
                    Result += ' start=' + Spec.SnappedAt('start', No);
                end;
            'view':
                begin
                    ListPage.SetTableView(Row);
                    P.Trap();
                    ListPage.Run();
                    Result += ' start=' + Spec.SnappedAt('start', No);
                end;
            'onopen':
                begin
                    Spec.SetOpenMode('apply');
                    P.Trap();
                    Page.Run(Page::"TP Handed List");
                    Spec.SetOpenMode('');
                    Result += ' start=' + Spec.SnappedAt('start', No) + ' end=' + Spec.SnappedAt('end', No);
                end;
            'action':
                begin
                    P.OpenView();
                    P.ApplySpec.Invoke();
                    Result += ' act=' + Spec.SnappedAt('action', No);
                end;
            'tpset':
                begin
                    P.OpenView();
                    SetList(P, No, Spec.SpecText());
                    Result += ' text=' + Spec.SpecText();
                end;
        end;
        Result += ' page=' + ReadList(P, No);
        P.Close();
        if No in [6, 7] then
            Result := Result.Replace(Format(Value1), '<f1>').Replace(Format(Value2), '<f2>');
        exit(Result);
    end;

    local procedure Matrix(Source: Text; Form: Text; var Observer: Codeunit "Probe Observer")
    var
        Nos: List of [Integer];
        No: Integer;
    begin
        Initialize();
        Nos.AddRange(2, 4, 5, 1, 6, 7, 8, 9);
        foreach No in Nos do
            Note(Observer, TypeName(No), Cell(Source, No, Form));
    end;

    [Test]
    procedure Handed_Matrix_Equal()
    // CLAIM: a filter of a single value on a record handed to Page.Run reads, on a Boolean, Option or Enum field, as the stored number (an OR as Rec.GetFilter reads it), and on Integer, Decimal, Date, Code and Text as Rec.GetFilter reads it (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('handed', 'eq', Observer);
        Observer.Expect('Boolean', 'rec=<no> start=<no> page=0');
        Observer.Expect('Option', 'rec=Quote start=Quote page=0');
        Observer.Expect('Enum', 'rec=Alpha start=Alpha page=10');
        Observer.Expect('Integer', 'rec=2 start=2 page=2');
        Observer.Expect('Decimal', 'rec=<f1> start=<f1> page=<f1>');
        Observer.Expect('Date', 'rec=<f1> start=<f1> page=<f1>');
        Observer.Expect('Code', 'rec=B2 start=B2 page=B2');
        Observer.Expect('Text', 'rec=Beta two start=Beta two page=Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure Handed_Matrix_Range()
    // CLAIM: a filter of a range a..b on a record handed to Page.Run reads, on a Boolean, Option or Enum field, as the stored number (an OR as Rec.GetFilter reads it), and on Integer, Decimal, Date, Code and Text as Rec.GetFilter reads it (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('handed', 'range', Observer);
        Observer.Expect('Boolean', 'rec=<no>..<yes> start=<no>..<yes> page=0..1');
        Observer.Expect('Option', 'rec=Quote..Order start=Quote..Order page=0..1');
        Observer.Expect('Enum', 'rec=Alpha..Beta start=Alpha..Beta page=10..20');
        Observer.Expect('Integer', 'rec=2..4 start=2..4 page=2..4');
        Observer.Expect('Decimal', 'rec=<f1>..<f2> start=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Date', 'rec=<f1>..<f2> start=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Code', 'rec=B2..C3 start=B2..C3 page=B2..C3');
        Observer.Expect('Text', 'rec=Beta two..Gamma start=Beta two..Gamma page=Beta two..Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure Handed_Matrix_NotEqual()
    // CLAIM: a filter of <>a on a record handed to Page.Run reads, on a Boolean, Option or Enum field, as the stored number (an OR as Rec.GetFilter reads it), and on Integer, Decimal, Date, Code and Text as Rec.GetFilter reads it (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('handed', 'ne', Observer);
        Observer.Expect('Boolean', 'rec=<><no> start=<><no> page=<>0');
        Observer.Expect('Option', 'rec=<>Quote start=<>Quote page=<>0');
        Observer.Expect('Enum', 'rec=<>Alpha start=<>Alpha page=<>10');
        Observer.Expect('Integer', 'rec=<>2 start=<>2 page=<>2');
        Observer.Expect('Decimal', 'rec=<><f1> start=<><f1> page=<><f1>');
        Observer.Expect('Date', 'rec=<><f1> start=<><f1> page=<><f1>');
        Observer.Expect('Code', 'rec=<>B2 start=<>B2 page=<>B2');
        Observer.Expect('Text', 'rec=<>Beta two start=<>Beta two page=<>Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure Handed_Matrix_Or()
    // CLAIM: a filter of an OR a|b on a record handed to Page.Run reads, on a Boolean, Option or Enum field, as the stored number (an OR as Rec.GetFilter reads it), and on Integer, Decimal, Date, Code and Text as Rec.GetFilter reads it (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('handed', 'or', Observer);
        Observer.Expect('Boolean', 'rec=<no>|<yes> start=<no>|<yes> page=<no>|<yes>');
        Observer.Expect('Option', 'rec=Quote|Order start=Quote|Order page=Quote|Order');
        Observer.Expect('Enum', 'rec=Alpha|Beta start=Alpha|Beta page=Alpha|Beta');
        Observer.Expect('Integer', 'rec=2|4 start=2|4 page=2|4');
        Observer.Expect('Decimal', 'rec=<f1>|<f2> start=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Date', 'rec=<f1>|<f2> start=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Code', 'rec=B2|C3 start=B2|C3 page=B2|C3');
        Observer.Expect('Text', 'rec=Beta two|Gamma start=Beta two|Gamma page=Beta two|Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure View_Matrix_Equal()
    // CLAIM: the same filter of a single value, set by SetTableView on a page variable, reads as the handed one (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('view', 'eq', Observer);
        Observer.Expect('Boolean', 'rec=<no> start=<no> page=0');
        Observer.Expect('Option', 'rec=Quote start=Quote page=0');
        Observer.Expect('Enum', 'rec=Alpha start=Alpha page=10');
        Observer.Expect('Integer', 'rec=2 start=2 page=2');
        Observer.Expect('Decimal', 'rec=<f1> start=<f1> page=<f1>');
        Observer.Expect('Date', 'rec=<f1> start=<f1> page=<f1>');
        Observer.Expect('Code', 'rec=B2 start=B2 page=B2');
        Observer.Expect('Text', 'rec=Beta two start=Beta two page=Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure View_Matrix_Range()
    // CLAIM: the same filter of a range a..b, set by SetTableView on a page variable, reads as the handed one (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('view', 'range', Observer);
        Observer.Expect('Boolean', 'rec=<no>..<yes> start=<no>..<yes> page=0..1');
        Observer.Expect('Option', 'rec=Quote..Order start=Quote..Order page=0..1');
        Observer.Expect('Enum', 'rec=Alpha..Beta start=Alpha..Beta page=10..20');
        Observer.Expect('Integer', 'rec=2..4 start=2..4 page=2..4');
        Observer.Expect('Decimal', 'rec=<f1>..<f2> start=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Date', 'rec=<f1>..<f2> start=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Code', 'rec=B2..C3 start=B2..C3 page=B2..C3');
        Observer.Expect('Text', 'rec=Beta two..Gamma start=Beta two..Gamma page=Beta two..Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure View_Matrix_NotEqual()
    // CLAIM: the same filter of <>a, set by SetTableView on a page variable, reads as the handed one (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('view', 'ne', Observer);
        Observer.Expect('Boolean', 'rec=<><no> start=<><no> page=<>0');
        Observer.Expect('Option', 'rec=<>Quote start=<>Quote page=<>0');
        Observer.Expect('Enum', 'rec=<>Alpha start=<>Alpha page=<>10');
        Observer.Expect('Integer', 'rec=<>2 start=<>2 page=<>2');
        Observer.Expect('Decimal', 'rec=<><f1> start=<><f1> page=<><f1>');
        Observer.Expect('Date', 'rec=<><f1> start=<><f1> page=<><f1>');
        Observer.Expect('Code', 'rec=<>B2 start=<>B2 page=<>B2');
        Observer.Expect('Text', 'rec=<>Beta two start=<>Beta two page=<>Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure View_Matrix_Or()
    // CLAIM: the same filter of an OR a|b, set by SetTableView on a page variable, reads as the handed one (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('view', 'or', Observer);
        Observer.Expect('Boolean', 'rec=<no>|<yes> start=<no>|<yes> page=<no>|<yes>');
        Observer.Expect('Option', 'rec=Quote|Order start=Quote|Order page=Quote|Order');
        Observer.Expect('Enum', 'rec=Alpha|Beta start=Alpha|Beta page=Alpha|Beta');
        Observer.Expect('Integer', 'rec=2|4 start=2|4 page=2|4');
        Observer.Expect('Decimal', 'rec=<f1>|<f2> start=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Date', 'rec=<f1>|<f2> start=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Code', 'rec=B2|C3 start=B2|C3 page=B2|C3');
        Observer.Expect('Text', 'rec=Beta two|Gamma start=Beta two|Gamma page=Beta two|Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_Matrix_Equal()
    // CLAIM: the same filter of a single value, set by OnOpenPage, reads as the handed one, and Rec.GetFilter in the page reads the Boolean words where the TestPage reads numbers (header facts 1 and 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('onopen', 'eq', Observer);
        Observer.Expect('Boolean', 'rec=<no> start= end=<no> page=0');
        Observer.Expect('Option', 'rec=Quote start= end=Quote page=0');
        Observer.Expect('Enum', 'rec=Alpha start= end=Alpha page=10');
        Observer.Expect('Integer', 'rec=2 start= end=2 page=2');
        Observer.Expect('Decimal', 'rec=<f1> start= end=<f1> page=<f1>');
        Observer.Expect('Date', 'rec=<f1> start= end=<f1> page=<f1>');
        Observer.Expect('Code', 'rec=B2 start= end=B2 page=B2');
        Observer.Expect('Text', 'rec=Beta two start= end=Beta two page=Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_Matrix_Range()
    // CLAIM: the same filter of a range a..b, set by OnOpenPage, reads as the handed one, and Rec.GetFilter in the page reads the Boolean words where the TestPage reads numbers (header facts 1 and 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('onopen', 'range', Observer);
        Observer.Expect('Boolean', 'rec=<no>..<yes> start= end=<no>..<yes> page=0..1');
        Observer.Expect('Option', 'rec=Quote..Order start= end=Quote..Order page=0..1');
        Observer.Expect('Enum', 'rec=Alpha..Beta start= end=Alpha..Beta page=10..20');
        Observer.Expect('Integer', 'rec=2..4 start= end=2..4 page=2..4');
        Observer.Expect('Decimal', 'rec=<f1>..<f2> start= end=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Date', 'rec=<f1>..<f2> start= end=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Code', 'rec=B2..C3 start= end=B2..C3 page=B2..C3');
        Observer.Expect('Text', 'rec=Beta two..Gamma start= end=Beta two..Gamma page=Beta two..Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_Matrix_NotEqual()
    // CLAIM: the same filter of <>a, set by OnOpenPage, reads as the handed one, and Rec.GetFilter in the page reads the Boolean words where the TestPage reads numbers (header facts 1 and 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('onopen', 'ne', Observer);
        Observer.Expect('Boolean', 'rec=<><no> start= end=<><no> page=<>0');
        Observer.Expect('Option', 'rec=<>Quote start= end=<>Quote page=<>0');
        Observer.Expect('Enum', 'rec=<>Alpha start= end=<>Alpha page=<>10');
        Observer.Expect('Integer', 'rec=<>2 start= end=<>2 page=<>2');
        Observer.Expect('Decimal', 'rec=<><f1> start= end=<><f1> page=<><f1>');
        Observer.Expect('Date', 'rec=<><f1> start= end=<><f1> page=<><f1>');
        Observer.Expect('Code', 'rec=<>B2 start= end=<>B2 page=<>B2');
        Observer.Expect('Text', 'rec=<>Beta two start= end=<>Beta two page=<>Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_Matrix_Or()
    // CLAIM: the same filter of an OR a|b, set by OnOpenPage, reads as the handed one, and Rec.GetFilter in the page reads the Boolean words where the TestPage reads numbers (header facts 1 and 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('onopen', 'or', Observer);
        Observer.Expect('Boolean', 'rec=<no>|<yes> start= end=<no>|<yes> page=<no>|<yes>');
        Observer.Expect('Option', 'rec=Quote|Order start= end=Quote|Order page=Quote|Order');
        Observer.Expect('Enum', 'rec=Alpha|Beta start= end=Alpha|Beta page=Alpha|Beta');
        Observer.Expect('Integer', 'rec=2|4 start= end=2|4 page=2|4');
        Observer.Expect('Decimal', 'rec=<f1>|<f2> start= end=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Date', 'rec=<f1>|<f2> start= end=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Code', 'rec=B2|C3 start= end=B2|C3 page=B2|C3');
        Observer.Expect('Text', 'rec=Beta two|Gamma start= end=Beta two|Gamma page=Beta two|Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure Action_Matrix_Equal()
    // CLAIM: the same filter of a single value, set by an action, reads as the handed one (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('action', 'eq', Observer);
        Observer.Expect('Boolean', 'rec=<no> act=<no> page=0');
        Observer.Expect('Option', 'rec=Quote act=Quote page=0');
        Observer.Expect('Enum', 'rec=Alpha act=Alpha page=10');
        Observer.Expect('Integer', 'rec=2 act=2 page=2');
        Observer.Expect('Decimal', 'rec=<f1> act=<f1> page=<f1>');
        Observer.Expect('Date', 'rec=<f1> act=<f1> page=<f1>');
        Observer.Expect('Code', 'rec=B2 act=B2 page=B2');
        Observer.Expect('Text', 'rec=Beta two act=Beta two page=Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure Action_Matrix_Range()
    // CLAIM: the same filter of a range a..b, set by an action, reads as the handed one (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('action', 'range', Observer);
        Observer.Expect('Boolean', 'rec=<no>..<yes> act=<no>..<yes> page=0..1');
        Observer.Expect('Option', 'rec=Quote..Order act=Quote..Order page=0..1');
        Observer.Expect('Enum', 'rec=Alpha..Beta act=Alpha..Beta page=10..20');
        Observer.Expect('Integer', 'rec=2..4 act=2..4 page=2..4');
        Observer.Expect('Decimal', 'rec=<f1>..<f2> act=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Date', 'rec=<f1>..<f2> act=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Code', 'rec=B2..C3 act=B2..C3 page=B2..C3');
        Observer.Expect('Text', 'rec=Beta two..Gamma act=Beta two..Gamma page=Beta two..Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure Action_Matrix_NotEqual()
    // CLAIM: the same filter of <>a, set by an action, reads as the handed one (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('action', 'ne', Observer);
        Observer.Expect('Boolean', 'rec=<><no> act=<><no> page=<>0');
        Observer.Expect('Option', 'rec=<>Quote act=<>Quote page=<>0');
        Observer.Expect('Enum', 'rec=<>Alpha act=<>Alpha page=<>10');
        Observer.Expect('Integer', 'rec=<>2 act=<>2 page=<>2');
        Observer.Expect('Decimal', 'rec=<><f1> act=<><f1> page=<><f1>');
        Observer.Expect('Date', 'rec=<><f1> act=<><f1> page=<><f1>');
        Observer.Expect('Code', 'rec=<>B2 act=<>B2 page=<>B2');
        Observer.Expect('Text', 'rec=<>Beta two act=<>Beta two page=<>Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure Action_Matrix_Or()
    // CLAIM: the same filter of an OR a|b, set by an action, reads as the handed one (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('action', 'or', Observer);
        Observer.Expect('Boolean', 'rec=<no>|<yes> act=<no>|<yes> page=<no>|<yes>');
        Observer.Expect('Option', 'rec=Quote|Order act=Quote|Order page=Quote|Order');
        Observer.Expect('Enum', 'rec=Alpha|Beta act=Alpha|Beta page=Alpha|Beta');
        Observer.Expect('Integer', 'rec=2|4 act=2|4 page=2|4');
        Observer.Expect('Decimal', 'rec=<f1>|<f2> act=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Date', 'rec=<f1>|<f2> act=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Code', 'rec=B2|C3 act=B2|C3 page=B2|C3');
        Observer.Expect('Text', 'rec=Beta two|Gamma act=Beta two|Gamma page=Beta two|Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_Matrix_Equal()
    // CLAIM: TestPage.Filter.SetFilter of a single value on a field with no filter yet reads as Rec.GetFilter reads it for a value and an OR, and as the number for a range or <> on a Boolean, Option or Enum field (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('tpset', 'eq', Observer);
        Observer.Expect('Boolean', 'rec=<no> text=<no> page=<no>');
        Observer.Expect('Option', 'rec=Quote text=0 page=Quote');
        Observer.Expect('Enum', 'rec=Alpha text=Alpha page=Alpha');
        Observer.Expect('Integer', 'rec=2 text=2 page=2');
        Observer.Expect('Decimal', 'rec=<f1> text=<f1> page=<f1>');
        Observer.Expect('Date', 'rec=<f1> text=<f1> page=<f1>');
        Observer.Expect('Code', 'rec=B2 text=B2 page=B2');
        Observer.Expect('Text', 'rec=Beta two text=Beta two page=Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_Matrix_Range()
    // CLAIM: TestPage.Filter.SetFilter of a range a..b on a field with no filter yet reads as Rec.GetFilter reads it for a value and an OR, and as the number for a range or <> on a Boolean, Option or Enum field (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('tpset', 'range', Observer);
        Observer.Expect('Boolean', 'rec=<no>..<yes> text=<no>..<yes> page=0..1');
        Observer.Expect('Option', 'rec=Quote..Order text=0..1 page=0..1');
        Observer.Expect('Enum', 'rec=Alpha..Beta text=Alpha..Beta page=10..20');
        Observer.Expect('Integer', 'rec=2..4 text=2..4 page=2..4');
        Observer.Expect('Decimal', 'rec=<f1>..<f2> text=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Date', 'rec=<f1>..<f2> text=<f1>..<f2> page=<f1>..<f2>');
        Observer.Expect('Code', 'rec=B2..C3 text=B2..C3 page=B2..C3');
        Observer.Expect('Text', 'rec=Beta two..Gamma text=Beta two..Gamma page=Beta two..Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_Matrix_NotEqual()
    // CLAIM: TestPage.Filter.SetFilter of <>a on a field with no filter yet reads as Rec.GetFilter reads it for a value and an OR, and as the number for a range or <> on a Boolean, Option or Enum field (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('tpset', 'ne', Observer);
        Observer.Expect('Boolean', 'rec=<><no> text=<><no> page=<>0');
        Observer.Expect('Option', 'rec=<>Quote text=<>0 page=<>0');
        Observer.Expect('Enum', 'rec=<>Alpha text=<>Alpha page=<>10');
        Observer.Expect('Integer', 'rec=<>2 text=<>2 page=<>2');
        Observer.Expect('Decimal', 'rec=<><f1> text=<><f1> page=<><f1>');
        Observer.Expect('Date', 'rec=<><f1> text=<><f1> page=<><f1>');
        Observer.Expect('Code', 'rec=<>B2 text=<>B2 page=<>B2');
        Observer.Expect('Text', 'rec=<>Beta two text=<>Beta two page=<>Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_Matrix_Or()
    // CLAIM: TestPage.Filter.SetFilter of an OR a|b on a field with no filter yet reads as Rec.GetFilter reads it for a value and an OR, and as the number for a range or <> on a Boolean, Option or Enum field (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Matrix('tpset', 'or', Observer);
        Observer.Expect('Boolean', 'rec=<no>|<yes> text=<no>|<yes> page=<no>|<yes>');
        Observer.Expect('Option', 'rec=Quote|Order text=0|1 page=Quote|Order');
        Observer.Expect('Enum', 'rec=Alpha|Beta text=Alpha|Beta page=Alpha|Beta');
        Observer.Expect('Integer', 'rec=2|4 text=2|4 page=2|4');
        Observer.Expect('Decimal', 'rec=<f1>|<f2> text=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Date', 'rec=<f1>|<f2> text=<f1>|<f2> page=<f1>|<f2>');
        Observer.Expect('Code', 'rec=B2|C3 text=B2|C3 page=B2|C3');
        Observer.Expect('Text', 'rec=Beta two|Gamma text=Beta two|Gamma page=Beta two|Gamma');
        Observer.Verify();
    end;


    // ---- the page sets its own filter: OnOpenPage, an action, a reopen of the same TestPage variable ----

    local procedure RunList(Mode: Text; var Row: Record "TP Handed Row"): Text
    var
        P: TestPage "TP Handed List";
        Result: Text;
    begin
        Spec.ClearSnaps();
        Spec.SetOpenMode(Mode);
        P.Trap();
        Page.Run(Page::"TP Handed List", Row);
        Spec.SetOpenMode('');
        Result := AllList(P) + ' rows=' + WalkList(P) + ' | start=' + Spec.SnappedAll('start') + ' end=' + Spec.SnappedAll('end');
        P.Close();
        exit(Result);
    end;

    local procedure OpenList(How: Text; Mode: Text): Text
    var
        P: TestPage "TP Handed List";
        Result: Text;
    begin
        Spec.ClearSnaps();
        Spec.SetOpenMode(Mode);
        case How of
            'run':
                begin
                    P.Trap();
                    Page.Run(Page::"TP Handed List");
                end;
            'view':
                P.OpenView();
            'edit':
                P.OpenEdit();
        end;
        Spec.SetOpenMode('');
        Result := AllList(P) + ' rows=' + WalkList(P) + ' | start=' + Spec.SnappedAll('start') + ' end=' + Spec.SnappedAll('end');
        P.Close();
        exit(Result);
    end;

    [Test]
    procedure OnOpenPage_SetsBooleanOverHandedFilter()
    // CLAIM: what OnOpenPage leaves in Rec is what the page shows over a handed filter: the last filter on Flag wins, Rec.SetRange(Flag) and Rec.Reset clear it, a filter on another field stays (header fact 2).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP Handed Row";
    begin
        Initialize();
        Row.SetRange(Flag, false);
        Note(Observer, 'handed false, OnOpenPage SetRange true', RunList('flag-range-true', Row));
        Note(Observer, 'handed false, OnOpenPage SetFilter %1 true', RunList('flag-filter-true', Row));
        Row.SetRange(Flag, true);
        Note(Observer, 'handed true, OnOpenPage SetRange true', RunList('flag-range-true', Row));
        Note(Observer, 'handed true, OnOpenPage SetRange false', RunList('flag-range-false', Row));
        Note(Observer, 'handed true, OnOpenPage clears the field', RunList('flag-cleared', Row));
        Note(Observer, 'handed true, OnOpenPage Reset', RunList('reset', Row));
        Note(Observer, 'handed true, OnOpenPage does nothing', RunList('', Row));
        Row.Reset();
        Row.SetRange(Shown, true);
        Note(Observer, 'handed Shown true, OnOpenPage SetRange Flag true', RunList('flag-range-true', Row));
        Observer.Expect('handed false, OnOpenPage SetRange true', 'Flag=1 rows=2,4, | start=2=<no> end=2=<yes>');
        Observer.Expect('handed false, OnOpenPage SetFilter %1 true', 'Flag=1 rows=2,4, | start=2=<no> end=2=<yes>');
        Observer.Expect('handed true, OnOpenPage SetRange true', 'Flag=1 rows=2,4, | start=2=<yes> end=2=<yes>');
        Observer.Expect('handed true, OnOpenPage SetRange false', 'Flag=0 rows=1,3, | start=2=<yes> end=2=<no>');
        Observer.Expect('handed true, OnOpenPage clears the field', '- rows=1,2,3,4, | start=2=<yes> end=-');
        Observer.Expect('handed true, OnOpenPage Reset', '- rows=1,2,3,4, | start=2=<yes> end=-');
        Observer.Expect('handed true, OnOpenPage does nothing', 'Flag=1 rows=2,4, | start=2=<yes> end=2=<yes>');
        Observer.Expect('handed Shown true, OnOpenPage SetRange Flag true', 'Flag=1 Shown=1 rows=4, | start=3=<yes> end=2=<yes> 3=<yes>');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpenPage_SetsBoolean_NoHandedFilter()
    // CLAIM: a Boolean filter that OnOpenPage sets reads as 1 or 0 through the TestPage on Page.Run, OpenView and OpenEdit with no handed record (header facts 1 and 2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'Page.Run SetRange true', OpenList('run', 'flag-range-true'));
        Note(Observer, 'Page.Run SetFilter %1 true', OpenList('run', 'flag-filter-true'));
        Note(Observer, 'Page.Run SetRange false', OpenList('run', 'flag-range-false'));
        Note(Observer, 'OpenView SetRange true', OpenList('view', 'flag-range-true'));
        Note(Observer, 'OpenView SetFilter %1 true', OpenList('view', 'flag-filter-true'));
        Note(Observer, 'OpenView Shown SetRange true', OpenList('view', 'shown-range-true'));
        Note(Observer, 'OpenEdit SetRange true', OpenList('edit', 'flag-range-true'));
        Observer.Expect('Page.Run SetRange true', 'Flag=1 rows=2,4, | start=- end=2=<yes>');
        Observer.Expect('Page.Run SetFilter %1 true', 'Flag=1 rows=2,4, | start=- end=2=<yes>');
        Observer.Expect('Page.Run SetRange false', 'Flag=0 rows=1,3, | start=- end=2=<no>');
        Observer.Expect('OpenView SetRange true', 'Flag=1 rows=2,4, | start=- end=2=<yes>');
        Observer.Expect('OpenView SetFilter %1 true', 'Flag=1 rows=2,4, | start=- end=2=<yes>');
        Observer.Expect('OpenView Shown SetRange true', 'Shown=1 rows=3,4, | start=- end=3=<yes>');
        Observer.Expect('OpenEdit SetRange true', 'Flag=1 rows=2,4, | start=- end=2=<yes>');
        Observer.Verify();
    end;

    [Test]
    procedure Action_SetsBoolean()
    // CLAIM: a Boolean filter that an action sets (SetRange, SetFilter with %1, with CurrPage.Update, over a handed filter) replaces the earlier one and reads as 1 or 0 (header facts 1 and 2).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP Handed Row";
        P: TestPage "TP Handed List";
    begin
        Initialize();
        P.OpenView();
        P.FlagTrue.Invoke();
        Note(Observer, 'FlagTrue SetRange', AllList(P) + ' rows=' + WalkList(P) + ' | act=' + Spec.SnappedAll('action'));
        P.FlagFilterTrue.Invoke();
        Note(Observer, 'then FlagFilterTrue SetFilter %1', AllList(P) + ' rows=' + WalkList(P) + ' | act=' + Spec.SnappedAll('action'));
        P.FlagFalse.Invoke();
        Note(Observer, 'then FlagFalse SetRange', AllList(P) + ' rows=' + WalkList(P) + ' | act=' + Spec.SnappedAll('action'));
        P.Close();
        Spec.ClearSnaps();
        Spec.Define(2, 'eq', true, false);
        P.OpenView();
        P.ApplySpecUpdate.Invoke();
        Note(Observer, 'ApplySpecUpdate (CurrPage.Update)', AllList(P) + ' rows=' + WalkList(P) + ' | act=' + Spec.SnappedAll('action'));
        P.Close();
        Spec.ClearSnaps();
        Row.SetRange(Flag, false);
        P.Trap();
        Page.Run(Page::"TP Handed List", Row);
        P.ReadOnly.Invoke();
        Note(Observer, 'handed false, ReadOnly action', AllList(P) + ' | act=' + Spec.SnappedAll('action'));
        P.FlagTrue.Invoke();
        Note(Observer, 'handed false, then FlagTrue', AllList(P) + ' rows=' + WalkList(P) + ' | act=' + Spec.SnappedAll('action'));
        P.Close();
        Observer.Expect('FlagTrue SetRange', 'Flag=1 rows=2,4, | act=2=<yes>');
        Observer.Expect('then FlagFilterTrue SetFilter %1', 'Flag=1 rows=2,4, | act=2=<yes>');
        Observer.Expect('then FlagFalse SetRange', 'Flag=0 rows=1,3, | act=2=<no>');
        Observer.Expect('ApplySpecUpdate (CurrPage.Update)', 'Flag=1 rows=2,4, | act=2=<yes>');
        Observer.Expect('handed false, ReadOnly action', 'Flag=0 | act=2=<no>');
        Observer.Expect('handed false, then FlagTrue', 'Flag=1 rows=2,4, | act=2=<yes>');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageVariable_RunCloseOpenView()
    // CLAIM: after P.Close() the same TestPage variable reads no filter after OpenView, OpenEdit, Page.Run without a record, or Page.Run with another record (header fact 6).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP Handed Row";
        P: TestPage "TP Handed List";
    begin
        Initialize();
        Row.SetRange(Flag, true);
        Row.SetRange(Id, 2, 4);
        P.Trap();
        Page.Run(Page::"TP Handed List", Row);
        Note(Observer, 'Run handed', AllList(P) + ' rows=' + WalkList(P));
        P.Close();
        P.OpenView();
        Note(Observer, 'then OpenView', AllList(P) + ' rows=' + WalkList(P));
        P.Close();
        P.OpenEdit();
        Note(Observer, 'then OpenEdit', AllList(P) + ' rows=' + WalkList(P));
        P.Close();
        P.Trap();
        Page.Run(Page::"TP Handed List");
        Note(Observer, 'then Run without a record', AllList(P) + ' rows=' + WalkList(P));
        P.Close();
        Row.Reset();
        Row.SetRange(Shown, true);
        P.Trap();
        Page.Run(Page::"TP Handed List", Row);
        Note(Observer, 'then Run handed Shown', AllList(P) + ' rows=' + WalkList(P));
        P.Close();
        P.OpenView();
        Note(Observer, 'then OpenView again', AllList(P) + ' rows=' + WalkList(P));
        P.Filter.SetFilter(Flag, '1');
        P.Close();
        P.OpenView();
        Note(Observer, 'OpenView after a TestPage SetFilter and Close', AllList(P) + ' rows=' + WalkList(P));
        P.Close();
        Observer.Expect('Run handed', 'Id=2..4 Flag=1 rows=2,4,');
        Observer.Expect('then OpenView', '- rows=1,2,3,4,');
        Observer.Expect('then OpenEdit', '- rows=1,2,3,4,');
        Observer.Expect('then Run without a record', '- rows=1,2,3,4,');
        Observer.Expect('then Run handed Shown', 'Shown=1 rows=3,4,');
        Observer.Expect('then OpenView again', '- rows=1,2,3,4,');
        Observer.Expect('OpenView after a TestPage SetFilter and Close', '- rows=1,2,3,4,');
        Observer.Verify();
    end;

    // ---- a Card, a temporary list ----

    local procedure CardCase(How: Text): Text
    var
        Row: Record "TP Handed Row";
        CardPage: Page "TP Handed Card";
        P: TestPage "TP Handed Card";
        Result: Text;
    begin
        Row.SetRange(Flag, true);
        Row.SetRange(Opt, Row.Opt::"Order");
        Row.SetFilter(Kind, '<>%1', "TP Handed Kind"::Beta);
        Row.SetRange(Id, 2, 4);
        Spec.ClearSnaps();
        case How of
            'handed':
                begin
                    P.Trap();
                    Page.Run(Page::"TP Handed Card", Row);
                end;
            'view':
                begin
                    CardPage.SetTableView(Row);
                    P.Trap();
                    CardPage.Run();
                end;
            'onopen':
                begin
                    Spec.SetOpenMode('flag-range-true');
                    P.Trap();
                    Page.Run(Page::"TP Handed Card");
                    Spec.SetOpenMode('');
                end;
            'action':
                begin
                    P.OpenView();
                    P.FlagTrue.Invoke();
                end;
            'tpset':
                begin
                    P.OpenView();
                    SetCard(P, 2, '1');
                    SetCard(P, 4, 'Order');
                    SetCard(P, 5, '<>Beta');
                    SetCard(P, 1, '2..4');
                end;
        end;
        Result := AllCard(P) + ' id=' + P.IdCtl.Value() + ' | start=' + Spec.SnappedAll('start') + ' act=' + Spec.SnappedAll('action');
        P.Close();
        exit(Result);
    end;

    [Test]
    procedure Card_FiltersBySource()
    // CLAIM: on a Card, a filter from a handed record, SetTableView, OnOpenPage, an action and TestPage.Filter.SetFilter reads as on a List (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'handed', CardCase('handed'));
        Note(Observer, 'SetTableView', CardCase('view'));
        Note(Observer, 'OnOpenPage', CardCase('onopen'));
        Note(Observer, 'action', CardCase('action'));
        Note(Observer, 'TestPage SetFilter', CardCase('tpset'));
        Observer.Expect('handed', 'Id=2..4 Flag=1 Opt=1 Kind=<>20 id=4 | start=1=2..4 2=<yes> 4=Order 5=<>Beta act=-');
        Observer.Expect('SetTableView', 'Id=2..4 Flag=1 Opt=1 Kind=<>20 id=4 | start=1=2..4 2=<yes> 4=Order 5=<>Beta act=-');
        Observer.Expect('OnOpenPage', 'Flag=1 id=2 | start=- act=-');
        Observer.Expect('action', 'Flag=1 id=2 | start=- act=2=<yes>');
        Observer.Expect('TestPage SetFilter', 'Id=2..4 Flag=1 Opt=1 Kind=<>20 id=4 | start=- act=-');
        Observer.Verify();
    end;

    local procedure TempCase(How: Text): Text
    var
        Row: Record "TP Handed Row";
        TempRow: Record "TP Handed Row" temporary;
        ListPage: Page "TP Handed Temp List";
        P: TestPage "TP Handed Temp List";
        Result: Text;
    begin
        Row.SetRange(Flag, true);
        Row.SetRange(Opt, Row.Opt::"Order");
        Row.SetFilter(Kind, '<>%1', "TP Handed Kind"::Beta);
        Row.SetRange(Id, 2, 4);
        TempRow.CopyFilters(Row);
        Spec.ClearSnaps();
        case How of
            'handed':
                begin
                    P.Trap();
                    Page.Run(Page::"TP Handed Temp List", Row);
                end;
            'handed-temp':
                begin
                    P.Trap();
                    Page.Run(Page::"TP Handed Temp List", TempRow);
                end;
            'view':
                begin
                    ListPage.SetTableView(Row);
                    P.Trap();
                    ListPage.Run();
                end;
            'view-temp':
                begin
                    ListPage.SetTableView(TempRow);
                    P.Trap();
                    ListPage.Run();
                end;
            'onopen':
                begin
                    Spec.SetOpenMode('flag-range-true');
                    P.Trap();
                    Page.Run(Page::"TP Handed Temp List");
                    Spec.SetOpenMode('');
                end;
            'action':
                begin
                    P.OpenView();
                    P.FlagTrue.Invoke();
                end;
            'tpset':
                begin
                    P.OpenView();
                    SetTemp(P, 2, '1');
                    SetTemp(P, 4, 'Order');
                    SetTemp(P, 5, '<>Beta');
                    SetTemp(P, 1, '2..4');
                end;
        end;
        Result := AllTemp(P) + ' | start=' + Spec.SnappedAll('start') + ' act=' + Spec.SnappedAll('action');
        P.Close();
        exit(Result);
    end;

    [Test]
    procedure TemporaryList_FiltersBySource()
    // CLAIM: on a temporary List, a filter from a handed database or temporary record, SetTableView, OnOpenPage, an action and TestPage.Filter.SetFilter reads as on a List (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'handed database record', TempCase('handed'));
        Note(Observer, 'handed temporary record', TempCase('handed-temp'));
        Note(Observer, 'SetTableView database record', TempCase('view'));
        Note(Observer, 'SetTableView temporary record', TempCase('view-temp'));
        Note(Observer, 'OnOpenPage', TempCase('onopen'));
        Note(Observer, 'action', TempCase('action'));
        Note(Observer, 'TestPage SetFilter', TempCase('tpset'));
        Observer.Expect('handed database record', 'Id=2..4 Flag=1 Opt=1 Kind=<>20 | start=1=2..4 2=<yes> 4=Order 5=<>Beta act=-');
        Observer.Expect('handed temporary record', 'Id=2..4 Flag=1 Opt=1 Kind=<>20 | start=1=2..4 2=<yes> 4=Order 5=<>Beta act=-');
        Observer.Expect('SetTableView database record', 'Id=2..4 Flag=1 Opt=1 Kind=<>20 | start=1=2..4 2=<yes> 4=Order 5=<>Beta act=-');
        Observer.Expect('SetTableView temporary record', 'Id=2..4 Flag=1 Opt=1 Kind=<>20 | start=1=2..4 2=<yes> 4=Order 5=<>Beta act=-');
        Observer.Expect('OnOpenPage', 'Flag=1 | start=- act=-');
        Observer.Expect('action', 'Flag=1 | start=- act=2=<yes>');
        Observer.Expect('TestPage SetFilter', 'Id=2..4 Flag=1 Opt=1 Kind=<>20 | start=- act=-');
        Observer.Verify();
    end;

    // ---- TestPage SetFilter texts on the Boolean field, no handed filter and a handed one ----

    [TryFunction]
    local procedure TrySetList(var P: TestPage "TP Handed List"; No: Integer; Txt: Text)
    begin
        SetList(P, No, Txt);
    end;

    // The text, then: read at once, read again, after walking the rows, after a SetFilter on Shown.
    local procedure TextCase(Handed: Boolean; Txt: Text): Text
    var
        Row: Record "TP Handed Row";
        P: TestPage "TP Handed List";
        Result: Text;
    begin
        if Handed then begin
            Row.SetRange(Flag, true);
            P.Trap();
            Page.Run(Page::"TP Handed List", Row);
        end else
            P.OpenView();
        ClearLastError();
        if not TrySetList(P, 2, Txt) then
            Result := 'error=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Result += 'at once=' + ReadList(P, 2);
        Result += ' again=' + ReadList(P, 2);
        Result += ' rows=' + WalkList(P);
        Result += ' after walk=' + ReadList(P, 2);
        SetList(P, 3, '1');
        Result += ' after Shown set=' + ReadList(P, 2) + ' shown=' + ReadList(P, 3);
        P.Close();
        exit(Result);
    end;

    [Test]
    procedure TestPageSetFilter_BooleanTexts_NoHandedFilter()
    // CLAIM: TestPage.Filter.SetFilter on a Boolean with no filter applies Yes, 1, No and 0, and does not apply true, false, yes, TRUE and =1, with no error (header fact 4).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'Yes', TextCase(false, 'Yes'));
        Note(Observer, 'yes', TextCase(false, 'yes'));
        Note(Observer, 'true', TextCase(false, 'true'));
        Note(Observer, 'TRUE', TextCase(false, 'TRUE'));
        Note(Observer, '1', TextCase(false, '1'));
        Note(Observer, '=1', TextCase(false, '=1'));
        Note(Observer, 'No', TextCase(false, 'No'));
        Note(Observer, 'false', TextCase(false, 'false'));
        Note(Observer, '0', TextCase(false, '0'));
        Observer.Expect('Yes', 'at once=<yes> again=<yes> rows=2,4, after walk=<yes> after Shown set=<yes> shown=<yes>');
        Observer.Expect('yes', 'at once= again= rows=1,2,3,4, after walk= after Shown set= shown=<yes>');
        Observer.Expect('true', 'at once= again= rows=1,2,3,4, after walk= after Shown set= shown=<yes>');
        Observer.Expect('TRUE', 'at once= again= rows=1,2,3,4, after walk= after Shown set= shown=<yes>');
        Observer.Expect('1', 'at once=<yes> again=<yes> rows=2,4, after walk=<yes> after Shown set=<yes> shown=<yes>');
        Observer.Expect('=1', 'at once= again= rows=1,2,3,4, after walk= after Shown set= shown=<yes>');
        Observer.Expect('No', 'at once=<no> again=<no> rows=1,3, after walk=<no> after Shown set=<no> shown=<yes>');
        Observer.Expect('false', 'at once= again= rows=1,2,3,4, after walk= after Shown set= shown=<yes>');
        Observer.Expect('0', 'at once=<no> again=<no> rows=1,3, after walk=<no> after Shown set=<no> shown=<yes>');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_BooleanTexts_OverHandedFilter()
    // CLAIM: over a handed Flag filter, TestPage.Filter.SetFilter with Yes, 1, No or 0 replaces it and every filter of the page reads as a number, while true and false are not applied and the handed filter stays (header facts 4 and 5).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'Yes', TextCase(true, 'Yes'));
        Note(Observer, 'true', TextCase(true, 'true'));
        Note(Observer, '1', TextCase(true, '1'));
        Note(Observer, 'No', TextCase(true, 'No'));
        Note(Observer, 'false', TextCase(true, 'false'));
        Note(Observer, '0', TextCase(true, '0'));
        Observer.Expect('Yes', 'at once=1 again=1 rows=2,4, after walk=1 after Shown set=1 shown=<yes>');
        Observer.Expect('true', 'at once=1 again=1 rows=2,4, after walk=1 after Shown set=1 shown=<yes>');
        Observer.Expect('1', 'at once=1 again=1 rows=2,4, after walk=1 after Shown set=1 shown=<yes>');
        Observer.Expect('No', 'at once=0 again=0 rows=1,3, after walk=0 after Shown set=0 shown=<yes>');
        Observer.Expect('false', 'at once=1 again=1 rows=2,4, after walk=1 after Shown set=1 shown=<yes>');
        Observer.Expect('0', 'at once=0 again=0 rows=1,3, after walk=0 after Shown set=0 shown=<yes>');
        Observer.Verify();
    end;

    // ---- what a later TestPage SetFilter does to the texts of the earlier ones ----

    local procedure Step(var Observer: Codeunit "Probe Observer"; var P: TestPage "TP Handed List"; StepName: Text; No: Integer; Txt: Text)
    begin
        SetList(P, No, Txt);
        Note(Observer, StepName, AllList(P));
    end;

    [Test]
    procedure TestPageSetFilter_Sequence_NoHandedFilter()
    // CLAIM: several TestPage.Filter.SetFilter calls on fields with no filter each read as Rec.GetFilter reads them, until a replace turns every filter of the page into numbers, and a clear does not turn them back (header facts 4 and 5).
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP Handed List";
    begin
        Initialize();
        P.OpenView();
        Step(Observer, P, 'Flag Yes', 2, 'Yes');
        Step(Observer, P, 'Shown Yes', 3, 'Yes');
        Step(Observer, P, 'Opt Order', 4, 'Order');
        Step(Observer, P, 'Kind Beta', 5, 'Beta');
        Step(Observer, P, 'Txt Beta two', 9, 'Beta two');
        Step(Observer, P, 'Tag B2', 8, 'B2');
        Step(Observer, P, 'Id 2..4', 1, '2..4');
        Step(Observer, P, 'Flag No', 2, 'No');
        Step(Observer, P, 'Flag cleared', 2, '');
        Note(Observer, 'rows', WalkList(P));
        Note(Observer, 'all after rows', AllList(P));
        P.Close();
        Observer.Expect('Flag Yes', 'Flag=<yes>');
        Observer.Expect('Shown Yes', 'Flag=<yes> Shown=<yes>');
        Observer.Expect('Opt Order', 'Flag=<yes> Shown=<yes> Opt=Order');
        Observer.Expect('Kind Beta', 'Flag=<yes> Shown=<yes> Opt=Order Kind=Beta');
        Observer.Expect('Txt Beta two', 'Flag=<yes> Shown=<yes> Opt=Order Kind=Beta Txt=Beta two');
        Observer.Expect('Tag B2', 'Flag=<yes> Shown=<yes> Opt=Order Kind=Beta Tag=B2 Txt=Beta two');
        Observer.Expect('Id 2..4', 'Id=2..4 Flag=<yes> Shown=<yes> Opt=Order Kind=Beta Tag=B2 Txt=Beta two');
        Observer.Expect('Flag No', 'Id=2..4 Flag=0 Shown=1 Opt=1 Kind=20 Tag=B2 Txt=Beta two');
        Observer.Expect('Flag cleared', 'Id=2..4 Shown=1 Opt=1 Kind=20 Tag=B2 Txt=Beta two');
        Observer.Expect('rows', 'none');
        Observer.Expect('all after rows', 'Id=2..4 Shown=1 Opt=1 Kind=20 Tag=B2 Txt=Beta two');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_Sequence_OverHandedFlag()
    // CLAIM: over a handed Flag filter, a SetFilter on fields with no filter (Shown, Opt, Id range, Txt) reads as Rec.GetFilter reads it, a SetFilter that replaces a filter (Flag) turns every filter of the page into numbers, and a clear does not turn them back (header facts 4 and 5).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP Handed Row";
        P: TestPage "TP Handed List";
    begin
        Initialize();
        Row.SetRange(Flag, true);
        P.Trap();
        Page.Run(Page::"TP Handed List", Row);
        Note(Observer, 'open', AllList(P));
        Step(Observer, P, 'Shown Yes', 3, 'Yes');
        Step(Observer, P, 'Opt Order', 4, 'Order');
        Step(Observer, P, 'Id 2..4', 1, '2..4');
        Step(Observer, P, 'Txt Beta two', 9, 'Beta two');
        Step(Observer, P, 'Flag No', 2, 'No');
        Step(Observer, P, 'Shown No', 3, 'No');
        Step(Observer, P, 'Flag cleared', 2, '');
        Note(Observer, 'rows', WalkList(P));
        P.Close();
        Observer.Expect('open', 'Flag=1');
        Observer.Expect('Shown Yes', 'Flag=1 Shown=<yes>');
        Observer.Expect('Opt Order', 'Flag=1 Shown=<yes> Opt=Order');
        Observer.Expect('Id 2..4', 'Id=2..4 Flag=1 Shown=<yes> Opt=Order');
        Observer.Expect('Txt Beta two', 'Id=2..4 Flag=1 Shown=<yes> Opt=Order Txt=Beta two');
        Observer.Expect('Flag No', 'Id=2..4 Flag=0 Shown=1 Opt=1 Txt=Beta two');
        Observer.Expect('Shown No', 'Id=2..4 Flag=0 Shown=0 Opt=1 Txt=Beta two');
        Observer.Expect('Flag cleared', 'Id=2..4 Shown=0 Opt=1 Txt=Beta two');
        Observer.Expect('rows', '2,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_Sequence_OverHandedId()
    // CLAIM: after a handed Id range, a SetFilter on Flag and Shown reads the words, and a replacing SetFilter on Id turns every filter into numbers (header facts 4 and 5).
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP Handed Row";
        P: TestPage "TP Handed List";
    begin
        Initialize();
        Row.SetRange(Id, 2, 4);
        P.Trap();
        Page.Run(Page::"TP Handed List", Row);
        Note(Observer, 'open', AllList(P));
        Step(Observer, P, 'Flag Yes', 2, 'Yes');
        Step(Observer, P, 'Shown Yes', 3, 'Yes');
        Step(Observer, P, 'Id 3', 1, '3');
        Step(Observer, P, 'Flag No', 2, 'No');
        Note(Observer, 'rows', WalkList(P));
        P.Close();
        Observer.Expect('open', 'Id=2..4');
        Observer.Expect('Flag Yes', 'Id=2..4 Flag=<yes>');
        Observer.Expect('Shown Yes', 'Id=2..4 Flag=<yes> Shown=<yes>');
        Observer.Expect('Id 3', 'Id=3 Flag=1 Shown=1');
        Observer.Expect('Flag No', 'Id=3 Flag=0 Shown=1');
        Observer.Expect('rows', '3,');
        Observer.Verify();
    end;

    local procedure StepNo(FieldName: Text): Integer
    begin
        case FieldName of
            'Id':
                exit(1);
            'Flag':
                exit(2);
            'Shown':
                exit(3);
            'Opt':
                exit(4);
            'Kind':
                exit(5);
            'Amount':
                exit(6);
            'Due':
                exit(7);
            'Tag':
                exit(8);
            'Txt':
                exit(9);
        end;
    end;

    // OpenView of the list ('list'), the card or the temporary list, then the TestPage SetFilter steps 'Field=text;Field=text', all the filters read
    // after each step. 'list-handed' opens the list with Flag = true handed.
    local procedure Steps(PageKind: Text; StepList: Text): Text
    var
        Row: Record "TP Handed Row";
        PL: TestPage "TP Handed List";
        PC: TestPage "TP Handed Card";
        PT: TestPage "TP Handed Temp List";
        Item: Text;
        Parts: List of [Text];
        Result: Text;
    begin
        case PageKind of
            'list':
                PL.OpenView();
            'list-handed':
                begin
                    Row.SetRange(Flag, true);
                    PL.Trap();
                    Page.Run(Page::"TP Handed List", Row);
                end;
            'card':
                PC.OpenView();
            'temp':
                PT.OpenView();
        end;
        foreach Item in StepList.Split(';') do begin
            Parts := Item.Split('=');
            case PageKind of
                'list', 'list-handed':
                    begin
                        SetList(PL, StepNo(Parts.Get(1)), Parts.Get(2));
                        Result += ' | ' + AllList(PL);
                    end;
                'card':
                    begin
                        SetCard(PC, StepNo(Parts.Get(1)), Parts.Get(2));
                        Result += ' | ' + AllCard(PC);
                    end;
                'temp':
                    begin
                        SetTemp(PT, StepNo(Parts.Get(1)), Parts.Get(2));
                        Result += ' | ' + AllTemp(PT);
                    end;
            end;
        end;
        case PageKind of
            'list', 'list-handed':
                PL.Close();
            'card':
                PC.Close();
            'temp':
                PT.Close();
        end;
        exit(Result);
    end;

    [Test]
    procedure TestPageSetFilter_Steps_Replace()
    // CLAIM: a TestPage.Filter.SetFilter that replaces a filter the field has, on Boolean, Option, Enum, Integer and Text, makes every filter of the page read as a number, and a clear does not (header fact 5).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'Flag Yes; Flag Yes', Steps('list', 'Flag=Yes;Flag=Yes'));
        Note(Observer, 'Flag Yes; Shown Yes; Flag cleared', Steps('list', 'Flag=Yes;Shown=Yes;Flag='));
        Note(Observer, 'Flag Yes; Shown Yes; Shown Yes', Steps('list', 'Flag=Yes;Shown=Yes;Shown=Yes'));
        Note(Observer, 'Opt Order; Opt Quote', Steps('list', 'Opt=Order;Opt=Quote'));
        Note(Observer, 'Kind Beta; Kind Gamma', Steps('list', 'Kind=Beta;Kind=Gamma'));
        Note(Observer, 'Flag Yes; Id 2..4; Id 3', Steps('list', 'Flag=Yes;Id=2..4;Id=3'));
        Note(Observer, 'Flag Yes; Txt Beta two; Txt Gamma', Steps('list', 'Flag=Yes;Txt=Beta two;Txt=Gamma'));
        Observer.Expect('Flag Yes; Flag Yes', ' | Flag=<yes> | Flag=1');
        Observer.Expect('Flag Yes; Shown Yes; Flag cleared', ' | Flag=<yes> | Flag=<yes> Shown=<yes> | Shown=<yes>');
        Observer.Expect('Flag Yes; Shown Yes; Shown Yes', ' | Flag=<yes> | Flag=<yes> Shown=<yes> | Flag=1 Shown=1');
        Observer.Expect('Opt Order; Opt Quote', ' | Opt=Order | Opt=0');
        Observer.Expect('Kind Beta; Kind Gamma', ' | Kind=Beta | Kind=30');
        Observer.Expect('Flag Yes; Id 2..4; Id 3', ' | Flag=<yes> | Id=2..4 Flag=<yes> | Id=3 Flag=1');
        Observer.Expect('Flag Yes; Txt Beta two; Txt Gamma', ' | Flag=<yes> | Flag=<yes> Txt=Beta two | Flag=1 Txt=Gamma');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_Steps_Fresh()
    // CLAIM: TestPage.Filter.SetFilter steps on fields with no filter read as Rec.GetFilter reads them; a <> on a Boolean, Option or Enum field or a replacing step turns the other filters of the page into numbers, while a fresh OR, a fresh range on Integer or Decimal, a clear and the texts that are not applied do not (header facts 4 and 5).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'Flag Yes; Opt Order; Kind <>Beta', Steps('list', 'Flag=Yes;Opt=Order;Kind=<>Beta'));
        Note(Observer, 'Flag Yes; Id 2..4; Opt Order', Steps('list', 'Flag=Yes;Id=2..4;Opt=Order'));
        Note(Observer, 'Flag Yes; Amount range; Opt Order', Steps('list', 'Flag=Yes;Amount=2.25..10.75;Opt=Order'));
        Note(Observer, 'Flag Yes; Opt Order|Quote; Kind Alpha|Beta', Steps('list', 'Flag=Yes;Opt=Order|Quote;Kind=Alpha|Beta'));
        Note(Observer, 'Flag Yes; Shown <>No; Opt Order', Steps('list', 'Flag=Yes;Shown=<>No;Opt=Order'));
        Note(Observer, 'Flag Yes; Flag Yes|No; Opt Order', Steps('list', 'Flag=Yes;Flag=Yes|No;Opt=Order'));
        Note(Observer, 'Shown Yes; Flag Yes; Flag Yes|No', Steps('list', 'Shown=Yes;Flag=Yes;Flag=Yes|No'));
        Note(Observer, 'Shown Yes; Flag Yes|No', Steps('list', 'Shown=Yes;Flag=Yes|No'));
        Note(Observer, 'Shown Yes; Flag true', Steps('list', 'Shown=Yes;Flag=true'));
        Note(Observer, 'Shown Yes; Flag Yes; Flag true', Steps('list', 'Shown=Yes;Flag=Yes;Flag=true'));
        Note(Observer, 'Shown Yes; Id 2..4; Id cleared', Steps('list', 'Shown=Yes;Id=2..4;Id='));
        Observer.Expect('Flag Yes; Opt Order; Kind <>Beta', ' | Flag=<yes> | Flag=<yes> Opt=Order | Flag=1 Opt=1 Kind=<>20');
        Observer.Expect('Flag Yes; Id 2..4; Opt Order', ' | Flag=<yes> | Id=2..4 Flag=<yes> | Id=2..4 Flag=<yes> Opt=Order');
        Observer.Expect('Flag Yes; Amount range; Opt Order', ' | Flag=<yes> | Flag=<yes> Amount=2.25..10.75 | Flag=<yes> Opt=Order Amount=2.25..10.75');
        Observer.Expect('Flag Yes; Opt Order|Quote; Kind Alpha|Beta', ' | Flag=<yes> | Flag=<yes> Opt=Order|Quote | Flag=<yes> Opt=Order|Quote Kind=Alpha|Beta');
        Observer.Expect('Flag Yes; Shown <>No; Opt Order', ' | Flag=<yes> | Flag=1 Shown=<>0 | Flag=1 Shown=<>0 Opt=Order');
        Observer.Expect('Flag Yes; Flag Yes|No; Opt Order', ' | Flag=<yes> | Flag=<yes>|<no> | Flag=<yes>|<no> Opt=Order');
        Observer.Expect('Shown Yes; Flag Yes; Flag Yes|No', ' | Shown=<yes> | Flag=<yes> Shown=<yes> | Flag=<yes>|<no> Shown=1');
        Observer.Expect('Shown Yes; Flag Yes|No', ' | Shown=<yes> | Flag=<yes>|<no> Shown=<yes>');
        Observer.Expect('Shown Yes; Flag true', ' | Shown=<yes> | Shown=<yes>');
        Observer.Expect('Shown Yes; Flag Yes; Flag true', ' | Shown=<yes> | Flag=<yes> Shown=<yes> | Flag=<yes> Shown=<yes>');
        Observer.Expect('Shown Yes; Id 2..4; Id cleared', ' | Shown=<yes> | Id=2..4 Shown=<yes> | Shown=<yes>');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetFilter_Steps_PageTypes()
    // CLAIM: the steps of several TestPage.Filter.SetFilter calls read the same on a List, a Card, a temporary List and a handed List (header fact 5).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'list', Steps('list', 'Flag=1;Opt=Order;Kind=<>Beta;Id=2..4'));
        Note(Observer, 'card', Steps('card', 'Flag=1;Opt=Order;Kind=<>Beta;Id=2..4'));
        Note(Observer, 'temporary list', Steps('temp', 'Flag=1;Opt=Order;Kind=<>Beta;Id=2..4'));
        Note(Observer, 'card, Flag replaced', Steps('card', 'Flag=Yes;Opt=Order;Flag=No'));
        Note(Observer, 'temporary list, Flag replaced', Steps('temp', 'Flag=Yes;Opt=Order;Flag=No'));
        Note(Observer, 'handed list, Opt fresh then Flag replaced', Steps('list-handed', 'Opt=Order;Flag=No'));
        Observer.Expect('list', ' | Flag=<yes> | Flag=<yes> Opt=Order | Flag=1 Opt=1 Kind=<>20 | Id=2..4 Flag=1 Opt=1 Kind=<>20');
        Observer.Expect('card', ' | Flag=<yes> | Flag=<yes> Opt=Order | Flag=1 Opt=1 Kind=<>20 | Id=2..4 Flag=1 Opt=1 Kind=<>20');
        Observer.Expect('temporary list', ' | Flag=<yes> | Flag=<yes> Opt=Order | Flag=1 Opt=1 Kind=<>20 | Id=2..4 Flag=1 Opt=1 Kind=<>20');
        Observer.Expect('card, Flag replaced', ' | Flag=<yes> | Flag=<yes> Opt=Order | Flag=0 Opt=1');
        Observer.Expect('temporary list, Flag replaced', ' | Flag=<yes> | Flag=<yes> Opt=Order | Flag=0 Opt=1');
        Observer.Expect('handed list, Opt fresh then Flag replaced', ' | Flag=1 Opt=Order | Flag=0 Opt=1');
        Observer.Verify();
    end;

    // ---- a handed filter group other than 0 ----

    local procedure GroupCase(Group: Integer; Form: Text): Text
    var
        Row: Record "TP Handed Row";
    begin
        Row.FilterGroup(Group);
        case Form of
            'range false':
                Row.SetRange(Flag, false);
            'filter false':
                Row.SetFilter(Flag, '%1', false);
            'ne true':
                Row.SetFilter(Flag, '<>%1', true);
            'option and range':
                begin
                    Row.SetRange(Opt, Row.Opt::"Order");
                    Row.SetRange(Id, 2, 4);
                end;
        end;
        Row.FilterGroup(0);
        exit(RunList('', Row));
    end;

    [Test]
    procedure Handed_FilterGroups_False()
    // CLAIM: a handed filter in filter group 2, 3 or 4 reads through TestPage.Filter.GetFilter as the stored number, as a group 0 filter does (header fact 1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Note(Observer, 'group 2 SetRange false', GroupCase(2, 'range false'));
        Note(Observer, 'group 2 SetFilter %1 false', GroupCase(2, 'filter false'));
        Note(Observer, 'group 2 <>%1 true', GroupCase(2, 'ne true'));
        Note(Observer, 'group 2 Option and Integer range', GroupCase(2, 'option and range'));
        Note(Observer, 'group 3 SetRange false', GroupCase(3, 'range false'));
        Note(Observer, 'group 4 SetRange false', GroupCase(4, 'range false'));
        Observer.Expect('group 2 SetRange false', 'Flag=0 rows=1,3, | start=- end=-');
        Observer.Expect('group 2 SetFilter %1 false', 'Flag=0 rows=1,3, | start=- end=-');
        Observer.Expect('group 2 <>%1 true', 'Flag=<>1 rows=1,3, | start=- end=-');
        Observer.Expect('group 2 Option and Integer range', 'Id=2..4 Opt=1 rows=2,4, | start=- end=-');
        Observer.Expect('group 3 SetRange false', 'Flag=0 rows=1,3, | start=- end=-');
        Observer.Expect('group 4 SetRange false', 'Flag=0 rows=1,3, | start=- end=-');
        Observer.Verify();
    end;

    // ---- the session language ----

    // GlobalLanguage is put back before a failure of the steps is raised, so the later tests of the codeunit do not run in German.
    [TryFunction]
    local procedure ObserveGerman(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "TP Handed Row";
        P: TestPage "TP Handed List";
    begin
        Row.SetRange(Flag, true);
        if Format(true) <> 'Yes' then
            Observer.Observe('language 1031 in effect', 'yes')
        else
            Observer.Observe('language 1031 in effect', 'no');
        if Row.GetFilter(Flag) = Format(true) then
            Observer.Observe('record', 'Format(true)')
        else
            Observer.Observe('record', Row.GetFilter(Flag));
        P.Trap();
        Page.Run(Page::"TP Handed List", Row);
        Observer.Observe('handed SetRange true', ReadList(P, 2));
        P.Close();
        Row.SetRange(Flag, false);
        Row.SetRange(Opt, Row.Opt::"Order");
        P.Trap();
        Page.Run(Page::"TP Handed List", Row);
        Observer.Observe('handed false and Option', AllList(P));
        P.Close();
    end;

    [Test]
    procedure Language_German_BooleanFilterText()
    // CLAIM: under GlobalLanguage 1031 Rec.GetFilter reads the Boolean in the language's word while the TestPage reads the number 1 (header fact 3).
    var
        Observer: Codeunit "Probe Observer";
        Language: Integer;
        Done: Boolean;
    begin
        Initialize();
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        Done := ObserveGerman(Observer);
        GlobalLanguage(Language);
        if not Done then
            Error(GetLastErrorText());
        Observer.Expect('language 1031 in effect', 'yes');
        Observer.Expect('record', 'Format(true)');
        Observer.Expect('handed SetRange true', '1');
        Observer.Expect('handed false and Option', 'Flag=0 Opt=1');
        Observer.Verify();
    end;
}
