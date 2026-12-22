// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 97430-97433 (TP TmpFilter Row, TP TmpFilter List, TP TmpFilter Phys List,
//   TP TmpFilter Tests)
// Probe: from al-runner issue 6924 (a search list on a temporary source table that an action fills; the test then filters on a Boolean
//   field of the source table that has no control on the page, with the text '=1', and calls First()).
// Area: TestPage.Filter.SetFilter on a Boolean field of a list page, crossed with
//   - the source table: temporary (SourceTableTemporary = true, rows written by an action) or a database table;
//   - the field: Hidden has NO control on the page (it is only read by StyleExpr), Shown has a control;
//   - the filter text: '=1', '=0', '=Yes', '=No', '=true', '=false', '1', '0';
//   - the action: Fill (DeleteAll, four rows, FindFirst, CurrPage.Update(false)), FillPlain (DeleteAll and four rows, nothing else),
//     FillOne (one row with Hidden = false and Shown = false, FindFirst, CurrPage.Update(false)).
//   Each case reads: the rows before the action, the rows after it, whether SetFilter raised (code and text), the filter read back,
//   and the rows First()/Next() walk afterwards ('none' when First() is false).
// The Handed_* tests (al-runner issue 10498): the filters of the record handed to the database list, read through
//   TestPage.Filter.GetFilter, by field type, filter form, filter group, how the page opens and a TestPage SetFilter after the
//   open; measured on a local BC 29 DE container.
// Already pinned elsewhere, not repeated: a filter on a Text field without a control on a database list (TestTestFilter.al,
//   TestFilter_SetFilter_AppliesToAFieldWithNoControlOnThePage), Record.SetFilter with Boolean words (TestFilterTextBooleanFindContracts.al,
//   SetFilter_BooleanField_AcceptedWords; BooleanFilterByLanguage.al), a filter on a field WITH a control on a temporary list that an
//   action rebuilt (UjTempList.al).
// local object: the page shape is what the test checks (SourceTableTemporary, a field with no control that StyleExpr reads).
// Observation form: every test ends in Finish(); the values are what BC produced.
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 97430 "TP TmpFilter Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Hidden; Boolean) { }
        field(4; Shown; Boolean) { }
        field(5; Kind; Option)
        {
            OptionMembers = Quote,"Order";
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 97431 "TP TmpFilter List"
{
    PageType = List;
    SourceTable = "TP TmpFilter Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    Caption = 'TP TmpFilter List';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id)
                {
                    ApplicationArea = All;
                    StyleExpr = Rec.Hidden;
                    Style = Strong;
                }
                field(NameCtl; Rec.Name)
                {
                    ApplicationArea = All;
                    StyleExpr = Rec.Hidden;
                    Style = Strong;
                }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    FourRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
            action(FillPlain)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    FourRows();
                end;
            }
            action(FillOne)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    AddRow(1, 'A', false, false, Rec.Kind::Quote);
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    local procedure FourRows()
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddRow(1, 'A', false, false, Rec.Kind::Quote);
        AddRow(2, 'B', true, false, Rec.Kind::"Order");
        AddRow(3, 'C', false, true, Rec.Kind::Quote);
        AddRow(4, 'D', true, true, Rec.Kind::"Order");
    end;

    local procedure AddRow(NewId: Integer; NewName: Text[30]; NewHidden: Boolean; NewShown: Boolean; NewKind: Option)
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.Name := NewName;
        Rec.Hidden := NewHidden;
        Rec.Shown := NewShown;
        Rec.Kind := NewKind;
        Rec.Insert();
    end;
}

page 97432 "TP TmpFilter Phys List"
{
    PageType = List;
    SourceTable = "TP TmpFilter Row";
    ApplicationArea = All;
    Caption = 'TP TmpFilter Phys List';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id)
                {
                    ApplicationArea = All;
                    StyleExpr = Rec.Hidden;
                    Style = Strong;
                }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(ShownCtl; Rec.Shown) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 97433 "TP TmpFilter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerResult: Text;

    local procedure Initialize()
    var
        Row: Record "TP TmpFilter Row";
    begin
        Row.DeleteAll();
        ClearLastError();
    end;

    local procedure Walk(var P: TestPage "TP TmpFilter List"): Text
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

    local procedure WalkPhys(var P: TestPage "TP TmpFilter Phys List"): Text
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

    [TryFunction]
    local procedure TrySet(var P: TestPage "TP TmpFilter List"; FieldName: Text; FilterText: Text)
    begin
        case FieldName of
            'Hidden':
                P.Filter.SetFilter(Hidden, FilterText);
            'Shown':
                P.Filter.SetFilter(Shown, FilterText);
            'Kind':
                P.Filter.SetFilter(Kind, FilterText);
        end;
    end;

    [TryFunction]
    local procedure TrySetPhys(var P: TestPage "TP TmpFilter Phys List"; FieldName: Text; FilterText: Text)
    begin
        case FieldName of
            'Hidden':
                P.Filter.SetFilter(Hidden, FilterText);
            'Shown':
                P.Filter.SetFilter(Shown, FilterText);
            'Kind':
                P.Filter.SetFilter(Kind, FilterText);
        end;
    end;

    local procedure ReadFilter(var P: TestPage "TP TmpFilter List"; FieldName: Text): Text
    begin
        case FieldName of
            'Hidden':
                exit(P.Filter.GetFilter(Hidden));
            'Shown':
                exit(P.Filter.GetFilter(Shown));
            'Kind':
                exit(P.Filter.GetFilter(Kind));
        end;
    end;

    local procedure ReadFilterPhys(var P: TestPage "TP TmpFilter Phys List"; FieldName: Text): Text
    begin
        case FieldName of
            'Hidden':
                exit(P.Filter.GetFilter(Hidden));
            'Shown':
                exit(P.Filter.GetFilter(Shown));
            'Kind':
                exit(P.Filter.GetFilter(Kind));
        end;
    end;

    local procedure InvokeFill(var P: TestPage "TP TmpFilter List"; ActionName: Text)
    begin
        case ActionName of
            'Fill':
                P.Fill.Invoke();
            'FillPlain':
                P.FillPlain.Invoke();
            'FillOne':
                P.FillOne.Invoke();
        end;
    end;

    // One case on the temporary list: open, action, one filter, walk.
    local procedure TempCase(ActionName: Text; FieldName: Text; FilterText: Text): Text
    var
        P: TestPage "TP TmpFilter List";
        Result: Text;
    begin
        P.OpenView();
        Result := 'open=' + Walk(P);
        InvokeFill(P, ActionName);
        Result += ' filled=' + Walk(P);
        ClearLastError();
        if TrySet(P, FieldName, FilterText) then begin
            Result += ' filter=' + ReadFilter(P, FieldName);
            Result += ' rows=' + Walk(P);
        end else
            Result += ' error=' + GetLastErrorCode() + ':' + GetLastErrorText();
        P.Close();
        exit(Result);
    end;

    // One case on the database list: three of the four rows exist before the page opens, one filter, walk.
    local procedure PhysCase(FieldName: Text; FilterText: Text): Text
    var
        P: TestPage "TP TmpFilter Phys List";
        Result: Text;
    begin
        P.OpenView();
        Result := 'open=' + WalkPhys(P);
        ClearLastError();
        if TrySetPhys(P, FieldName, FilterText) then begin
            Result += ' filter=' + ReadFilterPhys(P, FieldName);
            Result += ' rows=' + WalkPhys(P);
        end else
            Result += ' error=' + GetLastErrorCode() + ':' + GetLastErrorText();
        P.Close();
        exit(Result);
    end;

    local procedure SeedPhys()
    var
        Row: Record "TP TmpFilter Row";
    begin
        Row.DeleteAll();
        AddPhys(1, 'A', false, false, Row.Kind::Quote);
        AddPhys(2, 'B', true, false, Row.Kind::"Order");
        AddPhys(3, 'C', false, true, Row.Kind::Quote);
        AddPhys(4, 'D', true, true, Row.Kind::"Order");
    end;

    local procedure AddPhys(NewId: Integer; NewName: Text[30]; NewHidden: Boolean; NewShown: Boolean; NewKind: Option)
    var
        Row: Record "TP TmpFilter Row";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Name := NewName;
        Row.Hidden := NewHidden;
        Row.Shown := NewShown;
        Row.Kind := NewKind;
        Row.Insert();
    end;

    [Test]
    procedure TempList_Fill_FieldWithoutControl_BooleanTexts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=1', TempCase('Fill', 'Hidden', '=1'));
        Observer.Observe('=0', TempCase('Fill', 'Hidden', '=0'));
        Observer.Observe('=Yes', TempCase('Fill', 'Hidden', '=Yes'));
        Observer.Observe('=No', TempCase('Fill', 'Hidden', '=No'));
        Observer.Observe('=true', TempCase('Fill', 'Hidden', '=true'));
        Observer.Observe('=false', TempCase('Fill', 'Hidden', '=false'));
        Observer.Observe('1', TempCase('Fill', 'Hidden', '1'));
        Observer.Observe('0', TempCase('Fill', 'Hidden', '0'));
        Observer.Expect('=1', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=0', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=Yes', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=No', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=true', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=false', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('1', 'open=none filled=1,2,3,4, filter=Yes rows=2,4,');
        Observer.Expect('0', 'open=none filled=1,2,3,4, filter=No rows=1,3,');
        Observer.Verify();
    end;

    [Test]
    procedure TempList_Fill_FieldWithControl_BooleanTexts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('=1', TempCase('Fill', 'Shown', '=1'));
        Observer.Observe('=0', TempCase('Fill', 'Shown', '=0'));
        Observer.Observe('=Yes', TempCase('Fill', 'Shown', '=Yes'));
        Observer.Observe('=No', TempCase('Fill', 'Shown', '=No'));
        Observer.Observe('=true', TempCase('Fill', 'Shown', '=true'));
        Observer.Observe('=false', TempCase('Fill', 'Shown', '=false'));
        Observer.Observe('1', TempCase('Fill', 'Shown', '1'));
        Observer.Observe('0', TempCase('Fill', 'Shown', '0'));
        Observer.Expect('=1', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=0', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=Yes', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=No', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=true', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=false', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('1', 'open=none filled=1,2,3,4, filter=Yes rows=3,4,');
        Observer.Expect('0', 'open=none filled=1,2,3,4, filter=No rows=1,2,');
        Observer.Verify();
    end;

    [Test]
    procedure TempList_FillPlain_BothFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('hidden =1', TempCase('FillPlain', 'Hidden', '=1'));
        Observer.Observe('hidden =0', TempCase('FillPlain', 'Hidden', '=0'));
        Observer.Observe('hidden =Yes', TempCase('FillPlain', 'Hidden', '=Yes'));
        Observer.Observe('shown =1', TempCase('FillPlain', 'Shown', '=1'));
        Observer.Observe('shown =0', TempCase('FillPlain', 'Shown', '=0'));
        Observer.Observe('shown =Yes', TempCase('FillPlain', 'Shown', '=Yes'));
        Observer.Expect('hidden =1', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('hidden =0', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('hidden =Yes', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('shown =1', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('shown =0', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('shown =Yes', 'open=none filled=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Verify();
    end;

    [Test]
    procedure TempList_FillOne_BothFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // The only row has Hidden = false and Shown = false.
        Initialize();
        Observer.Observe('hidden =1', TempCase('FillOne', 'Hidden', '=1'));
        Observer.Observe('hidden =0', TempCase('FillOne', 'Hidden', '=0'));
        Observer.Observe('hidden =Yes', TempCase('FillOne', 'Hidden', '=Yes'));
        Observer.Observe('hidden =No', TempCase('FillOne', 'Hidden', '=No'));
        Observer.Observe('shown =1', TempCase('FillOne', 'Shown', '=1'));
        Observer.Observe('shown =0', TempCase('FillOne', 'Shown', '=0'));
        Observer.Observe('shown =Yes', TempCase('FillOne', 'Shown', '=Yes'));
        Observer.Observe('shown =No', TempCase('FillOne', 'Shown', '=No'));
        Observer.Expect('hidden =1', 'open=none filled=1, filter= rows=1,');
        Observer.Expect('hidden =0', 'open=none filled=1, filter= rows=1,');
        Observer.Expect('hidden =Yes', 'open=none filled=1, filter= rows=1,');
        Observer.Expect('hidden =No', 'open=none filled=1, filter= rows=1,');
        Observer.Expect('shown =1', 'open=none filled=1, filter= rows=1,');
        Observer.Expect('shown =0', 'open=none filled=1, filter= rows=1,');
        Observer.Expect('shown =Yes', 'open=none filled=1, filter= rows=1,');
        Observer.Expect('shown =No', 'open=none filled=1, filter= rows=1,');
        Observer.Verify();
    end;

    [Test]
    procedure TempList_FillOne_FirstThenTwoFiltersThenFirst()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP TmpFilter List";
    begin
        // The order of the reported test: the action, First(), a filter on the field without a control, a filter on an Option field
        // with a control, First().
        Initialize();
        P.OpenView();
        P.FillOne.Invoke();
        Observer.Observe('first after action', Format(P.First()) + '|' + P.IdCtl.Value());
        P.Filter.SetFilter(Hidden, '=1');
        Observer.Observe('hidden filter', P.Filter.GetFilter(Hidden));
        P.Filter.SetFilter(Kind, '=Quote');
        Observer.Observe('kind filter', P.Filter.GetFilter(Kind));
        Observer.Observe('first after filters', Format(P.First()));
        Observer.Observe('rows after filters', Walk(P));
        P.Close();
        Observer.Expect('first after action', 'Yes|1');
        Observer.Expect('hidden filter', '');
        Observer.Expect('kind filter', '');
        Observer.Expect('first after filters', 'Yes');
        Observer.Expect('rows after filters', '1,');
        Observer.Verify();
    end;

    [Test]
    procedure TempList_Fill_FirstThenTwoFiltersThenFirst()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP TmpFilter List";
    begin
        // Four rows: Hidden is true on rows 2 and 4, Kind is Quote on rows 1 and 3, so no row has both.
        Initialize();
        P.OpenView();
        P.Fill.Invoke();
        Observer.Observe('first after action', Format(P.First()) + '|' + P.IdCtl.Value());
        P.Filter.SetFilter(Hidden, '=1');
        Observer.Observe('rows after hidden filter', Walk(P));
        P.Filter.SetFilter(Kind, '=Quote');
        Observer.Observe('first after both filters', Format(P.First()));
        Observer.Observe('rows after both filters', Walk(P));
        P.Filter.SetFilter(Hidden, '=0');
        Observer.Observe('rows after hidden =0 and kind', Walk(P));
        P.Close();
        Observer.Expect('first after action', 'Yes|1');
        Observer.Expect('rows after hidden filter', '1,2,3,4,');
        Observer.Expect('first after both filters', 'Yes');
        Observer.Expect('rows after both filters', '1,2,3,4,');
        Observer.Expect('rows after hidden =0 and kind', '1,2,3,4,');
        Observer.Verify();
    end;

    [Test]
    procedure TempList_FilterBeforeAction_FieldWithoutControl()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP TmpFilter List";
    begin
        // The filter is set on the empty page; the action writes the rows afterwards.
        Initialize();
        P.OpenView();
        P.Filter.SetFilter(Hidden, '=1');
        Observer.Observe('rows before action', Walk(P));
        P.Fill.Invoke();
        Observer.Observe('filter after action', P.Filter.GetFilter(Hidden));
        Observer.Observe('rows after action', Walk(P));
        P.Close();
        Observer.Expect('rows before action', 'none');
        Observer.Expect('filter after action', '');
        Observer.Expect('rows after action', '1,2,3,4,');
        Observer.Verify();
    end;

    [Test]
    procedure DatabaseList_FieldWithoutControl_BooleanTexts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedPhys();
        Observer.Observe('=1', PhysCase('Hidden', '=1'));
        Observer.Observe('=0', PhysCase('Hidden', '=0'));
        Observer.Observe('=Yes', PhysCase('Hidden', '=Yes'));
        Observer.Observe('=No', PhysCase('Hidden', '=No'));
        Observer.Observe('=true', PhysCase('Hidden', '=true'));
        Observer.Observe('=false', PhysCase('Hidden', '=false'));
        Observer.Observe('1', PhysCase('Hidden', '1'));
        Observer.Observe('0', PhysCase('Hidden', '0'));
        Observer.Expect('=1', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=0', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=Yes', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=No', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=true', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=false', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('1', 'open=1,2,3,4, filter=Yes rows=2,4,');
        Observer.Expect('0', 'open=1,2,3,4, filter=No rows=1,3,');
        Observer.Verify();
    end;

    [Test]
    procedure DatabaseList_FieldWithControl_BooleanTexts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SeedPhys();
        Observer.Observe('=1', PhysCase('Shown', '=1'));
        Observer.Observe('=0', PhysCase('Shown', '=0'));
        Observer.Observe('=Yes', PhysCase('Shown', '=Yes'));
        Observer.Observe('=No', PhysCase('Shown', '=No'));
        Observer.Observe('=true', PhysCase('Shown', '=true'));
        Observer.Observe('=false', PhysCase('Shown', '=false'));
        Observer.Observe('1', PhysCase('Shown', '1'));
        Observer.Observe('0', PhysCase('Shown', '0'));
        Observer.Expect('=1', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=0', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=Yes', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=No', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=true', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('=false', 'open=1,2,3,4, filter= rows=1,2,3,4,');
        Observer.Expect('1', 'open=1,2,3,4, filter=Yes rows=3,4,');
        Observer.Expect('0', 'open=1,2,3,4, filter=No rows=1,2,');
        Observer.Verify();
    end;

    // ---- the record handed to the page: what TestPage.Filter.GetFilter reads (al-runner: testfilter-boolean-record-filter-number) ----
    // The record's filters on a database list, read through TestPage.Filter.GetFilter, crossed with the field type (Boolean with and
    // without a control, Option, Integer, Text), the filter form (SetRange, SetFilter with a value, a word, a digit, two values, <>),
    // the filter group, how the page opens (Page.Run, Page.RunModal, a page variable after SetTableView) and a TestPage SetFilter after
    // the open.

    local procedure HandedFilters(var P: TestPage "TP TmpFilter Phys List"): Text
    begin
        exit('hidden=' + P.Filter.GetFilter(Hidden) + ' shown=' + P.Filter.GetFilter(Shown) + ' kind=' + P.Filter.GetFilter(Kind)
            + ' id=' + P.Filter.GetFilter(Id) + ' name=' + P.Filter.GetFilter(Name));
    end;

    local procedure RunHanded(var Row: Record "TP TmpFilter Row"): Text
    var
        P: TestPage "TP TmpFilter Phys List";
        Result: Text;
    begin
        P.Trap();
        Page.Run(Page::"TP TmpFilter Phys List", Row);
        Result := HandedFilters(P) + ' rows=' + WalkPhys(P);
        P.Close();
        exit(Result);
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

    [Test]
    procedure Handed_SetRangeBooleans()
    // CLAIM: SetRange on Boolean fields of a record handed to a database list reads through TestPage.Filter.GetFilter as 1 or 0.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP TmpFilter Row";
    begin
        Initialize();
        SeedPhys();
        Row.SetRange(Hidden, true);
        Row.SetRange(Shown, false);
        Observer.Observe('page', RunHanded(Row));
        Note(Observer, 'record', Row.GetFilter(Hidden) + ' ' + Row.GetFilter(Shown));
        Row.Reset();
        Row.SetRange(Hidden, false);
        Observer.Observe('false', RunHanded(Row));
        Observer.Expect('page', 'hidden=1 shown=0 kind= id= name= rows=2,');
        Observer.Expect('record', '<yes> <no>');
        Observer.Expect('false', 'hidden=0 shown= kind= id= name= rows=1,3,');
        Observer.Verify();
    end;

    [Test]
    procedure Handed_SetFilterBooleanForms()
    // CLAIM: a Boolean SetFilter with %1, the word or the digit reads as 1, two values read as the words, <> reads <>1.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP TmpFilter Row";
    begin
        Initialize();
        SeedPhys();
        Row.SetFilter(Hidden, '%1', true);
        Row.SetFilter(Shown, Format(true));
        Observer.Observe('value and word', RunHanded(Row));
        Row.Reset();
        Row.SetFilter(Hidden, '1');
        Observer.Observe('digit', RunHanded(Row));
        Row.Reset();
        Row.SetFilter(Hidden, Format(true) + '|' + Format(false));
        Note(Observer, 'two values', RunHanded(Row));
        Row.Reset();
        Row.SetFilter(Hidden, '<>%1', true);
        Observer.Observe('not equal', RunHanded(Row));
        Observer.Expect('value and word', 'hidden=1 shown=1 kind= id= name= rows=4,');
        Observer.Expect('digit', 'hidden=1 shown= kind= id= name= rows=2,4,');
        Observer.Expect('two values', 'hidden=<yes>|<no> shown= kind= id= name= rows=1,2,3,4,');
        Observer.Expect('not equal', 'hidden=<>1 shown= kind= id= name= rows=1,3,');
        Observer.Verify();
    end;

    [Test]
    procedure Handed_OtherFieldTypes()
    // CLAIM: an Option, an Integer range and a Text filter of a handed record read as the Option number and as written.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP TmpFilter Row";
    begin
        Initialize();
        SeedPhys();
        Row.SetRange(Kind, Row.Kind::"Order");
        Row.SetRange(Id, 2, 4);
        Row.SetFilter(Name, 'B|D');
        Observer.Observe('page', RunHanded(Row));
        Observer.Observe('record kind', Row.GetFilter(Kind));
        Observer.Expect('page', 'hidden= shown= kind=1 id=2..4 name=B|D rows=2,4,');
        Observer.Expect('record kind', 'Order');
        Observer.Verify();
    end;

    [Test]
    procedure Handed_FilterGroup2()
    // CLAIM: a handed filter in filter group 2 reads as one in group 0.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP TmpFilter Row";
    begin
        Initialize();
        SeedPhys();
        Row.FilterGroup(2);
        Row.SetRange(Hidden, true);
        Row.FilterGroup(0);
        Observer.Observe('group 2', RunHanded(Row));
        Row.SetRange(Shown, true);
        Observer.Observe('group 2 and 0', RunHanded(Row));
        Observer.Expect('group 2', 'hidden=1 shown= kind= id= name= rows=2,4,');
        Observer.Expect('group 2 and 0', 'hidden=1 shown=1 kind= id= name= rows=4,');
        Observer.Verify();
    end;

    // Same on two runs: Shown reads the Boolean word after the first SetFilter (a field without a filter) and 1 after the second, which replaces the handed field's filter.
    [Test]
    procedure Handed_ThenTestPageSetFilter()
    // CLAIM: a TestPage SetFilter after the open reads the word on a field without a filter, 1 where it replaces the handed filter, and a clear does not turn the others back.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP TmpFilter Row";
        P: TestPage "TP TmpFilter Phys List";
    begin
        Initialize();
        SeedPhys();
        Row.SetRange(Hidden, true);
        P.Trap();
        Page.Run(Page::"TP TmpFilter Phys List", Row);
        Observer.Observe('open', HandedFilters(P) + ' rows=' + WalkPhys(P));
        P.Filter.SetFilter(Shown, '1');
        Note(Observer, 'other field set', HandedFilters(P) + ' rows=' + WalkPhys(P));
        P.Filter.SetFilter(Hidden, '0');
        Observer.Observe('same field set', HandedFilters(P) + ' rows=' + WalkPhys(P));
        P.Filter.SetFilter(Hidden, '');
        Observer.Observe('same field cleared', HandedFilters(P) + ' rows=' + WalkPhys(P));
        P.Close();
        Observer.Expect('open', 'hidden=1 shown= kind= id= name= rows=2,4,');
        Observer.Expect('other field set', 'hidden=1 shown=<yes> kind= id= name= rows=4,');
        Observer.Expect('same field set', 'hidden=0 shown=1 kind= id= name= rows=3,');
        Observer.Expect('same field cleared', 'hidden= shown=1 kind= id= name= rows=3,4,');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandedModalHandler(var P: TestPage "TP TmpFilter Phys List")
    begin
        HandlerResult := HandedFilters(P) + ' rows=' + WalkPhys(P);
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HandedModalHandler')]
    procedure Handed_RunModal()
    // CLAIM: Page.RunModal with a handed record reads the filters as Page.Run does.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP TmpFilter Row";
    begin
        Initialize();
        SeedPhys();
        Row.SetRange(Hidden, true);
        Row.SetRange(Kind, Row.Kind::"Order");
        Page.RunModal(Page::"TP TmpFilter Phys List", Row);
        Observer.Observe('modal', HandlerResult);
        Observer.Expect('modal', 'hidden=1 shown= kind=1 id= name= rows=2,4,');
        Observer.Verify();
    end;

    [Test]
    procedure Handed_PageVariableSetTableView()
    // CLAIM: SetTableView on a page variable reads the filter as a handed record does.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TP TmpFilter Row";
        ListPage: Page "TP TmpFilter Phys List";
        P: TestPage "TP TmpFilter Phys List";
    begin
        Initialize();
        SeedPhys();
        Row.SetRange(Hidden, true);
        ListPage.SetTableView(Row);
        P.Trap();
        ListPage.Run();
        Observer.Observe('page variable', HandedFilters(P) + ' rows=' + WalkPhys(P));
        P.Close();
        Observer.Expect('page variable', 'hidden=1 shown= kind= id= name= rows=2,4,');
        Observer.Verify();
    end;
}
