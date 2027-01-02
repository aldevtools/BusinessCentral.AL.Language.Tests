// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-saverecord-method
// Scope: in-scope
// local object: the table field's OnValidate that inserts the page's new line, and the code around CurrPage.SaveRecord() and
//   CurrPage.Update in the control's OnValidate, are what is under test
// Fixtures used: own table 95636, pages 95639 to 95641, codeunits 95637, 95638 and 95642, test codeunit 95643
// Area: the new line of a List page that the table field's OnValidate inserted (codeunit 97398 "LT NE Tests" and 97700 "LT NK
//   Tests" measure the writes around the save); here what else the validation can do around it.
//   boundary: Commit (in the table field after the insert, before the save, between the save and the Update), Codeunit.Run that
//     fails after a Commit, an error caught by a TryFunction, an error caught by asserterror (it takes the insert back), Confirm,
//     CalcFields on Rec (before the save, after it, before Update(true))
//   pages: a List page without triggers, and one with OnAfterGetRecord, OnAfterGetCurrRecord and a CardPart FactBox; the Commit
//     cells also with one row before the new line
//   not covered: a page that the validation runs, writes of another table (codeunit 97398), the other ways to open the page
// BC versions: 27, 28, 29
// Every expected value was measured on a local BC 28.5.
table 95636 "LT NC Line"
{
    fields
    {
        field(1; "Group Code"; Code[10]) { }
        field(2; "Entry No."; Integer) { AutoIncrement = true; }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            var
                Mode: Codeunit "LT NC Mode";
            begin
                if "Entry No." = 0 then
                    Insert(true);
                if Mode.Get() = 'commit in the table field' then begin
                    Commit();
                    Mode.Passed();
                end;
            end;
        }
        field(4; Value; Text[30]) { }
        field(5; "Same Group"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT NC Line" where("Group Code" = field("Group Code")));
        }
    }
    keys
    {
        key(PK; "Group Code", "Entry No.") { Clustered = true; }
    }
}

codeunit 95637 "LT NC Mode"
{
    SingleInstance = true;

    var
        Current: Text;
        Steps: Text;

    procedure Set(NewMode: Text)
    begin
        Current := NewMode;
        Steps := '';
    end;

    // The validation ran the step of the current mode and went on after it.
    procedure Passed()
    begin
        Steps += Current + ';';
    end;

    procedure TakeSteps(): Text
    begin
        exit(Steps);
    end;

    procedure Get(): Text
    begin
        exit(Current);
    end;
}

codeunit 95638 "LT NC Fails"
{
    trigger OnRun()
    begin
        Error('caught by Codeunit.Run');
    end;
}

page 95639 "LT NC Info"
{
    PageType = CardPart;
    SourceTable = "LT NC Line";

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Info; Info) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Info := Rec.Name;
    end;

    var
        Info: Text;
}

page 95640 "LT NC Lines"
{
    PageType = List;
    SourceTable = "LT NC Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        case Mode.Get() of
                            'commit before save':
                                begin
                                    Commit();
                                    Mode.Passed();
                                end;
                            'try before save':
                                if not ItFails() then
                                    Mode.Passed();
                            'error before save':
                                begin
                                    asserterror Error('taken back');
                                    Mode.Passed();
                                end;
                            'run before save':
                                begin
                                    Commit();
                                    if not Codeunit.Run(Codeunit::"LT NC Fails") then
                                        Mode.Passed();
                                end;
                            'calcfields before save':
                                begin
                                    Rec.CalcFields("Same Group");
                                    Mode.Passed();
                                end;
                        end;
                        if Mode.Get() = 'calcfields, then update true' then begin
                            Rec.CalcFields("Same Group");
                            CurrPage.Update(true);
                            Mode.Passed();
                            exit;
                        end;
                        CurrPage.SaveRecord();
                        case Mode.Get() of
                            'commit after save':
                                begin
                                    Commit();
                                    Mode.Passed();
                                end;
                            'try after save':
                                if not ItFails() then
                                    Mode.Passed();
                            'confirm after save':
                                if Confirm('Go on?') then
                                    Mode.Passed();
                            'calcfields after save':
                                begin
                                    Rec.CalcFields("Same Group");
                                    Mode.Passed();
                                end;
                        end;
                        CurrPage.Update(false);
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
    }

    [TryFunction]
    local procedure ItFails()
    begin
        Error('caught');
    end;

    var
        Mode: Codeunit "LT NC Mode";
}

page 95641 "LT NC Lines Box"
{
    PageType = List;
    SourceTable = "LT NC Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        case Mode.Get() of
                            'commit before save':
                                begin
                                    Commit();
                                    Mode.Passed();
                                end;
                            'try before save':
                                if not ItFails() then
                                    Mode.Passed();
                            'error before save':
                                begin
                                    asserterror Error('taken back');
                                    Mode.Passed();
                                end;
                            'run before save':
                                begin
                                    Commit();
                                    if not Codeunit.Run(Codeunit::"LT NC Fails") then
                                        Mode.Passed();
                                end;
                            'calcfields before save':
                                begin
                                    Rec.CalcFields("Same Group");
                                    Mode.Passed();
                                end;
                        end;
                        if Mode.Get() = 'calcfields, then update true' then begin
                            Rec.CalcFields("Same Group");
                            CurrPage.Update(true);
                            Mode.Passed();
                            exit;
                        end;
                        CurrPage.SaveRecord();
                        case Mode.Get() of
                            'commit after save':
                                begin
                                    Commit();
                                    Mode.Passed();
                                end;
                            'try after save':
                                if not ItFails() then
                                    Mode.Passed();
                            'confirm after save':
                                if Confirm('Go on?') then
                                    Mode.Passed();
                            'calcfields after save':
                                begin
                                    Rec.CalcFields("Same Group");
                                    Mode.Passed();
                                end;
                        end;
                        CurrPage.Update(false);
                    end;
                }
                field(Value; Rec.Value) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT NC Info")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Group Code"), "Entry No." = field("Entry No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        RowsRead += 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        RowsRead += 1;
    end;

    [TryFunction]
    local procedure ItFails()
    begin
        Error('caught');
    end;

    var
        Mode: Codeunit "LT NC Mode";
        RowsRead: Integer;
}

codeunit 95642 "LT NC Opener"
{
    procedure Open(WithFactBox: Boolean)
    var
        Line: Record "LT NC Line";
    begin
        Line.SetRange("Group Code", 'G1');
        if WithFactBox then
            Page.RunModal(Page::"LT NC Lines Box", Line)
        else
            Page.RunModal(Page::"LT NC Lines", Line);
    end;
}

codeunit 95643 "LT NC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ShownAfterName: Text;
        ShownAfterValue: Text;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CommitInTheTableField()
    // CLAIM: a Commit in the table field after its insert changes nothing: the line shows and saves the row.
    begin
        Initialize('commit in the table field');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit in the table field;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CommitInTheTableField_RowBefore()
    // CLAIM: a Commit in the table field after its insert changes nothing: the line shows and saves the row.
    begin
        Initialize('commit in the table field');
        AddRowBefore();
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit in the table field;', StepsPassed());
        Check('rows', 'B/;A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_CommitInTheTableField_WithFactBox()
    // CLAIM: a Commit in the table field after its insert changes nothing: the line shows and saves the row.
    begin
        Initialize('commit in the table field');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit in the table field;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_CommitInTheTableField_WithFactBox_RowBefore()
    // CLAIM: a Commit in the table field after its insert changes nothing: the line shows and saves the row.
    begin
        Initialize('commit in the table field');
        AddRowBefore();
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit in the table field;', StepsPassed());
        Check('rows', 'B/;A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CommitBeforeSaveRecord()
    // CLAIM: a Commit before CurrPage.SaveRecord changes nothing: the line shows and saves the row.
    begin
        Initialize('commit before save');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit before save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CommitBeforeSaveRecord_RowBefore()
    // CLAIM: a Commit before CurrPage.SaveRecord changes nothing: the line shows and saves the row.
    begin
        Initialize('commit before save');
        AddRowBefore();
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit before save;', StepsPassed());
        Check('rows', 'B/;A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_CommitBeforeSaveRecord_WithFactBox()
    // CLAIM: a Commit before CurrPage.SaveRecord changes nothing: the line shows and saves the row.
    begin
        Initialize('commit before save');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit before save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_CommitBeforeSaveRecord_WithFactBox_RowBefore()
    // CLAIM: a Commit before CurrPage.SaveRecord changes nothing: the line shows and saves the row.
    begin
        Initialize('commit before save');
        AddRowBefore();
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit before save;', StepsPassed());
        Check('rows', 'B/;A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CommitAfterSaveRecord()
    // CLAIM: a Commit between CurrPage.SaveRecord and CurrPage.Update(false) changes nothing: the line shows and saves the row.
    begin
        Initialize('commit after save');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit after save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CommitAfterSaveRecord_RowBefore()
    // CLAIM: a Commit between CurrPage.SaveRecord and CurrPage.Update(false) changes nothing: the line shows and saves the row.
    begin
        Initialize('commit after save');
        AddRowBefore();
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit after save;', StepsPassed());
        Check('rows', 'B/;A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_CommitAfterSaveRecord_WithFactBox()
    // CLAIM: a Commit between CurrPage.SaveRecord and CurrPage.Update(false) changes nothing: the line shows and saves the row.
    begin
        Initialize('commit after save');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit after save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_CommitAfterSaveRecord_WithFactBox_RowBefore()
    // CLAIM: a Commit between CurrPage.SaveRecord and CurrPage.Update(false) changes nothing: the line shows and saves the row.
    begin
        Initialize('commit after save');
        AddRowBefore();
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'commit after save;', StepsPassed());
        Check('rows', 'B/;A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_FailedCodeunitRunBeforeSaveRecord()
    // CLAIM: a Codeunit.Run that fails after a Commit takes nothing of the line back.
    begin
        Initialize('run before save');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'run before save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_FailedCodeunitRunBeforeSaveRecord_WithFactBox()
    // CLAIM: a Codeunit.Run that fails after a Commit takes nothing of the line back.
    begin
        Initialize('run before save');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'run before save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_TryFunctionErrorBeforeSaveRecord()
    // CLAIM: an error that a TryFunction caught before the save takes nothing of the line back.
    begin
        Initialize('try before save');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'try before save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_TryFunctionErrorBeforeSaveRecord_WithFactBox()
    // CLAIM: an error that a TryFunction caught before the save takes nothing of the line back.
    begin
        Initialize('try before save');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'try before save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_TryFunctionErrorAfterSaveRecord()
    // CLAIM: an error that a TryFunction caught after the save takes nothing of the line back.
    begin
        Initialize('try after save');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'try after save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_TryFunctionErrorAfterSaveRecord_WithFactBox()
    // CLAIM: an error that a TryFunction caught after the save takes nothing of the line back.
    begin
        Initialize('try after save');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'try after save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler,YesHandler')]
    procedure NewLine_ConfirmAfterSaveRecord()
    // CLAIM: a Confirm between CurrPage.SaveRecord and CurrPage.Update(false) changes nothing.
    begin
        Initialize('confirm after save');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'confirm after save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler,YesHandler')]
    procedure NewLine_ConfirmAfterSaveRecord_WithFactBox()
    // CLAIM: a Confirm between CurrPage.SaveRecord and CurrPage.Update(false) changes nothing.
    begin
        Initialize('confirm after save');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'confirm after save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CalcFieldsBeforeSaveRecord()
    // CLAIM: a FlowField value that Rec holds at CurrPage.SaveRecord changes nothing.
    begin
        Initialize('calcfields before save');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'calcfields before save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_CalcFieldsBeforeSaveRecord_WithFactBox()
    // CLAIM: a FlowField value that Rec holds at CurrPage.SaveRecord changes nothing.
    begin
        Initialize('calcfields before save');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'calcfields before save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CalcFieldsAfterSaveRecord()
    // CLAIM: a FlowField value that Rec holds at CurrPage.Update(false) changes nothing.
    begin
        Initialize('calcfields after save');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'calcfields after save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_CalcFieldsAfterSaveRecord_WithFactBox()
    // CLAIM: a FlowField value that Rec holds at CurrPage.Update(false) changes nothing.
    begin
        Initialize('calcfields after save');
        OpenLines(true);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'calcfields after save;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_CalcFieldsBeforeUpdateTrue()
    // CLAIM: a FlowField value that Rec holds at CurrPage.Update(true) changes nothing.
    begin
        Initialize('calcfields, then update true');
        OpenLines(false);
        Check('shown after the Name SetValue', 'A/', ShownAfterName);
        Check('shown after the Value SetValue', 'A/V', ShownAfterValue);
        Check('steps passed', 'calcfields, then update true;', StepsPassed());
        Check('rows', 'A/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_ErrorTakesTheInsertBack()
    // CLAIM: an error that asserterror caught takes the insert back; the page then stands on a new line without the name, which the next SetValue inserts.
    begin
        Initialize('error before save');
        OpenLines(false);
        Check('shown after the Name SetValue', '/', ShownAfterName);
        Check('shown after the Value SetValue', '/V', ShownAfterValue);
        Check('steps passed', 'error before save;', StepsPassed());
        Check('rows', '/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('LinesHandler')]
    procedure NewLine_ErrorTakesTheInsertBack_RowBefore()
    // CLAIM: an error that asserterror caught takes the insert back; the page then stands on the row before the line, which the next SetValue changes.
    begin
        Initialize('error before save');
        AddRowBefore();
        OpenLines(false);
        Check('shown after the Name SetValue', 'B/', ShownAfterName);
        Check('shown after the Value SetValue', 'B/V', ShownAfterValue);
        Check('steps passed', 'error before save;', StepsPassed());
        Check('rows', 'B/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_ErrorTakesTheInsertBack_WithFactBox()
    // CLAIM: an error that asserterror caught takes the insert back; the page then stands on a new line without the name, which the next SetValue inserts.
    begin
        Initialize('error before save');
        OpenLines(true);
        Check('shown after the Name SetValue', '/', ShownAfterName);
        Check('shown after the Value SetValue', '/V', ShownAfterValue);
        Check('steps passed', 'error before save;', StepsPassed());
        Check('rows', '/V;', StoredRows());
    end;

    [Test]
    [HandlerFunctions('BoxHandler')]
    procedure NewLine_ErrorTakesTheInsertBack_WithFactBox_RowBefore()
    // CLAIM: an error that asserterror caught takes the insert back; the page then stands on the row before the line, which the next SetValue changes.
    begin
        Initialize('error before save');
        AddRowBefore();
        OpenLines(true);
        Check('shown after the Name SetValue', 'B/', ShownAfterName);
        Check('shown after the Value SetValue', 'B/V', ShownAfterValue);
        Check('steps passed', 'error before save;', StepsPassed());
        Check('rows', 'B/V;', StoredRows());
    end;

    local procedure Initialize(NewMode: Text)
    var
        Line: Record "LT NC Line";
        Mode: Codeunit "LT NC Mode";
    begin
        Line.DeleteAll();
        Commit();
        Mode.Set(NewMode);
        ShownAfterName := '';
        ShownAfterValue := '';
    end;

    local procedure AddRowBefore()
    var
        Line: Record "LT NC Line";
    begin
        Line."Group Code" := 'G1';
        Line.Name := 'B';
        Line.Insert();
        Commit();
    end;

    local procedure OpenLines(WithFactBox: Boolean)
    var
        Opener: Codeunit "LT NC Opener";
    begin
        Opener.Open(WithFactBox);
    end;

    local procedure StepsPassed(): Text
    var
        Mode: Codeunit "LT NC Mode";
    begin
        exit(Mode.TakeSteps());
    end;

    local procedure StoredRows() Result: Text
    var
        Line: Record "LT NC Line";
    begin
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Value + ';';
            until Line.Next() = 0;
    end;

    local procedure Check(What: Text; Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('%1: expected %2, got %3', What, Expected, Actual);
    end;

    [ConfirmHandler]
    procedure YesHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Reply := true;
    end;

    [ModalPageHandler]
    procedure LinesHandler(var Lines: TestPage "LT NC Lines")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        ShownAfterName := Lines.Name.Value() + '/' + Lines.Value.Value();
        Lines.Value.SetValue('V');
        ShownAfterValue := Lines.Name.Value() + '/' + Lines.Value.Value();
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure BoxHandler(var Lines: TestPage "LT NC Lines Box")
    begin
        Lines.New();
        Lines.Name.SetValue('A');
        ShownAfterName := Lines.Name.Value() + '/' + Lines.Value.Value();
        Lines.Value.SetValue('V');
        ShownAfterValue := Lines.Name.Value() + '/' + Lines.Value.Value();
        Lines.OK().Invoke();
    end;
}
