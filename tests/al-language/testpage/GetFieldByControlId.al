// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-getfield-method
// Scope: in-scope
// local object: the pages' controls and the ids the compiler gives them are what is under test
// Fixtures used: shared Assert (60021); own tables 97701, 97711 and 97735, enum 97713, pages 97680-97690, 97695, 97696, 97699, 97700, 97702-97705, 97708, 97709, 97712, 97734-97737 and 97739-97742, page extensions 97706, 97710 and 97738; of the other page kinds: pages 97770-97779, 97782-97784, 97786, 97787, 97789 and 97794-97799, table and enum 97803, page extensions 97786, 97787, 97789, 97794 and 97796, tests 97707, 97691, 97734, 97737 and 97809
// Probe (al-runner issue 8832): TestPage.GetField and TestPart.GetField take the id the compiler gives a page control. The ids in
//   this file are FNV-1a (32 bit) over the UTF-16LE text of the declaring object's id followed by the control name as declared,
//   read as a signed number and made positive; the compiled app's SymbolReference.json lists the same ids. The issue's page (a List
//   with "No." and Name, page 97702), a second List with the same control names (97703), a Card with field controls of several
//   kinds, a label, groups, a part and an action (97704), the part's ListPart (97705), a page extension that adds a field (97706)
//   a Card with a cuegroup, a fixed, a grid and a FactBox part (97708), and a Card (97709) with a field the application area
//   hides, an action group and a field whose caption a page extension (97710) modifies.
//   Readings: the control's Value (and Caption) through GetField on the row the page stands on, a SetValue through GetField, and the
//   error text and code where GetField finds no field.
// BC versions: 27, 28, 29

table 97701 "LT GFI Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; "Unit Price"; Decimal) { }
        field(4; Note; Text[30]) { }
        field(5; Extra; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 97702 "LT GFI List"
{
    PageType = List;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 97703 "LT GFI Other List"
{
    PageType = List;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 97704 "LT GFI Card"
{
    PageType = Card;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
                field("Unit Price"; Rec."Unit Price") { }
                field(MixedCaseNote; Rec.Note) { }
                field(GlobalText; GlobalText)
                {
                    Caption = 'Global Text';
                }
                field(HiddenName; Rec.Name)
                {
                    Visible = false;
                }
                label(InfoLabel)
                {
                    Caption = 'Info';
                }
                group(Inner)
                {
                    field(InnerName; Rec.Name) { }
                }
            }
            group(HiddenGroup)
            {
                Visible = false;
                field(InHiddenGroup; Rec.Name) { }
            }
            part(Lines; "LT GFI Lines Part") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkIt)
            {
                trigger OnAction()
                begin
                    Rec.Note := 'marked';
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        GlobalText := 'G-' + Rec."No.";
    end;

    var
        GlobalText: Text[30];
}

page 97705 "LT GFI Lines Part"
{
    PageType = ListPart;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(PartName; Rec.Name) { }
                field(PartNo; Rec."No.") { }
            }
        }
    }
}

pageextension 97706 "LT GFI Card Ext" extends "LT GFI Card"
{
    layout
    {
        addlast(General)
        {
            field(ExtExtra; Rec.Extra) { }
        }
    }
}

page 97708 "LT GFI Cue Card"
{
    PageType = Card;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(CueName; Rec.Name) { }
            }
            fixed(FixedPart)
            {
                group(FixedGroup)
                {
                    field(FixedName; Rec.Name) { }
                }
            }
            grid(GridPart)
            {
                field(GridName; Rec.Name) { }
            }
        }
        area(FactBoxes)
        {
            part(Facts; "LT GFI Lines Part") { }
        }
    }
}

page 97709 "LT GFI Mod Card"
{
    PageType = Card;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { }
                field(SuiteNote; Rec.Note)
                {
                    ApplicationArea = Suite;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            group(Grp)
            {
                action(InnerAction)
                {
                    trigger OnAction()
                    begin
                        Rec.Note := 'acted';
                    end;
                }
            }
        }
    }
}

pageextension 97710 "LT GFI Mod Card Ext" extends "LT GFI Mod Card"
{
    layout
    {
        modify(Name)
        {
            Caption = 'Changed Name';
        }
    }
}

codeunit 97707 "LT GFI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT GFI Row";
    begin
        Row.DeleteAll();
        AddRow('R1', 'Alpha', 1.5, 'n1', 'x1');
        AddRow('R2', 'Beta', 2.25, 'n2', 'x2');
        Commit();
        Clear(Seen);
    end;

    local procedure AddRow(No: Code[20]; Name: Text[30]; UnitPrice: Decimal; NoteText: Text[30]; ExtraText: Text[30])
    var
        Row: Record "LT GFI Row";
    begin
        Row."No." := No;
        Row.Name := Name;
        Row."Unit Price" := UnitPrice;
        Row.Note := NoteText;
        Row.Extra := ExtraText;
        Row.Insert();
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryList(var Rows: TestPage "LT GFI List"; Id: Integer; var Shown: Text)
    begin
        Shown := Rows.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryOther(var Rows: TestPage "LT GFI Other List"; Id: Integer; var Shown: Text)
    begin
        Shown := Rows.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryCard(var Card: TestPage "LT GFI Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Card.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryPart(var Card: TestPage "LT GFI Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Card.Lines.GetField(Id).Value();
    end;

    local procedure ReadList(var Rows: TestPage "LT GFI List"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryList(Rows, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    local procedure ReadOther(var Rows: TestPage "LT GFI Other List"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryOther(Rows, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    local procedure ReadCard(var Card: TestPage "LT GFI Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCard(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    local procedure ReadPart(var Card: TestPage "LT GFI Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryPart(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryCue(var Card: TestPage "LT GFI Cue Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Card.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryFacts(var Card: TestPage "LT GFI Cue Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Card.Facts.GetField(Id).Value();
    end;

    local procedure ReadCue(var Card: TestPage "LT GFI Cue Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCue(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    local procedure ReadFacts(var Card: TestPage "LT GFI Cue Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryFacts(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryCardCaption(var Card: TestPage "LT GFI Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Card.GetField(Id).Caption();
    end;

    [TryFunction]
    local procedure TryCardVisible(var Card: TestPage "LT GFI Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Format(Card.GetField(Id).Visible());
    end;

    local procedure CardCaption(var Card: TestPage "LT GFI Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCardCaption(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    local procedure CardVisible(var Card: TestPage "LT GFI Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCardVisible(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryMod(var Card: TestPage "LT GFI Mod Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Card.GetField(Id).Value();
    end;

    local procedure ReadMod(var Card: TestPage "LT GFI Mod Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryMod(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // The issue's shape: the List stands on R1, then on R2; GetField by the id of Name and of "No." reads the row it stands on.
    [Test]
    procedure List_GetFieldByControlId_ReadsTheRow()
    var
        Rows: TestPage "LT GFI List";
    begin
        Initialize();
        Rows.OpenView();
        Rows.First();
        Note('name', ReadList(Rows, 2021824417));
        Note('no', ReadList(Rows, 153425479));
        Rows.Next();
        Note('next', ReadList(Rows, 2021824417) + '/' + ReadList(Rows, 153425479));
        Rows.Close();
        Expect('name', 'Alpha');
        Expect('no', 'R1');
        Expect('next', 'Beta/R2');
    end;

    // The same control names on another page have ids of their own: the other page's id of Name finds nothing.
    [Test]
    procedure OtherList_SameNames_IdsOfTheirOwnPage()
    var
        Rows: TestPage "LT GFI Other List";
    begin
        Initialize();
        Rows.OpenView();
        Rows.First();
        Note('own', ReadOther(Rows, 109586264) + '/' + ReadOther(Rows, 96040840));
        Note('other', ReadOther(Rows, 2021824417));
        Rows.Close();
        Expect('own', 'Alpha/R1');
        Expect('other', 'error TestFieldNotFound: The field with ID = 2021824417 is not found on the page.');
    end;

    // Ids no field of the page has: a name the page does not hold, the name in lower case, the repeater's name.
    [Test]
    procedure List_IdsOfNoField()
    var
        Rows: TestPage "LT GFI List";
    begin
        Initialize();
        Rows.OpenView();
        Rows.First();
        Note('missing', ReadList(Rows, 1537008046));
        Note('lower', ReadList(Rows, 1717459071));
        Note('repeater', ReadList(Rows, 1683664403));
        Rows.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1537008046 is not found on the page.');
        Expect('lower', 'error TestFieldNotFound: The field with ID = 1717459071 is not found on the page.');
        Expect('repeater', 'error TestFieldNotFound: The field with ID = 1683664403 is not found on the page.');
    end;

    // The Card's field controls: bound to a field (a quoted name, a name in mixed case, one in a nested group), to a page variable,
    // and a label.
    [Test]
    procedure Card_FieldControls()
    var
        Card: TestPage "LT GFI Card";
    begin
        Initialize();
        Card.OpenView();
        Note('no', ReadCard(Card, 558084351));
        Note('name', ReadCard(Card, 201861513));
        Note('price', ReadCard(Card, 669412059));
        Note('note', ReadCard(Card, 526571967));
        Note('global', ReadCard(Card, 1921904910));
        Note('inner', ReadCard(Card, 1812390415));
        Note('label', ReadCard(Card, 1397552416));
        Note('captions', Card.GetField(669412059).Caption() + '/' + Card.GetField(1921904910).Caption());
        Card.Close();
        Expect('no', 'R1');
        Expect('name', 'Alpha');
        Expect('price', '1.50');
        Expect('note', 'n1');
        Expect('global', 'G-R1');
        Expect('inner', 'Alpha');
        Expect('label', 'Info');
        Expect('captions', 'Unit Price/Global Text');
    end;

    // A field control with Visible = false and one in a group with Visible = false.
    [Test]
    procedure Card_HiddenControls()
    var
        Card: TestPage "LT GFI Card";
    begin
        Initialize();
        Card.OpenView();
        Note('hidden', ReadCard(Card, 1811926571));
        Note('ingroup', ReadCard(Card, 621122018));
        Card.Close();
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 1811926571 is not found on the page.');
        Expect('ingroup', 'error TestFieldNotFound: The field with ID = 621122018 is not found on the page.');
    end;

    // The ids of controls that are no field: the groups, the part, the action, the areas.
    [Test]
    procedure Card_OtherControlKinds()
    var
        Card: TestPage "LT GFI Card";
    begin
        Initialize();
        Card.OpenView();
        Note('group', ReadCard(Card, 45333458));
        Note('inner', ReadCard(Card, 182751126));
        Note('hiddengroup', ReadCard(Card, 830125693));
        Note('part', ReadCard(Card, 2105193259));
        Note('action', ReadCard(Card, 1170108248));
        Note('content', ReadCard(Card, 1462267929));
        Note('processing', ReadCard(Card, 356260187));
        Card.Close();
        Expect('group', 'error TestFieldNotFound: The field with ID = 45333458 is not found on the page.');
        Expect('inner', 'error TestFieldNotFound: The field with ID = 182751126 is not found on the page.');
        Expect('hiddengroup', 'error TestFieldNotFound: The field with ID = 830125693 is not found on the page.');
        Expect('part', '');
        Expect('action', 'error TestFieldNotFound: The field with ID = 1170108248 is not found on the page.');
        Expect('content', 'error TestFieldNotFound: The field with ID = 1462267929 is not found on the page.');
        Expect('processing', 'error TestFieldNotFound: The field with ID = 356260187 is not found on the page.');
    end;

    // SetValue through GetField: the Name control shows the value, and Close saves it.
    [Test]
    procedure Card_SetValueThroughGetField()
    var
        Card: TestPage "LT GFI Card";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GetField(201861513).SetValue('Zed');
        Note('shown', Card.Name.Value() + '/' + Card.GetField(1812390415).Value());
        Card.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('shown', 'Zed/Zed');
        Expect('stored', 'Zed');
    end;

    // A field a page extension adds has the id of the extension and its name (the extension's SymbolReference.json lists it). From
    // BC 28 GetField finds it by neither that id nor the base page's id with its name; BC 27 finds it by the extension's id.
    [Test]
    procedure Card_ExtensionControl()
    var
        Card: TestPage "LT GFI Card";
    begin
        Initialize();
        Card.OpenView();
        Note('ext', ReadCard(Card, 1335360081));
        Note('base', ReadCard(Card, 766046563));
        Card.Close();
#if BC28PLUS
        // BC 28 and later: GetField does not find a field a page extension adds.
        Expect('ext', 'error TestFieldNotFound: The field with ID = 1335360081 is not found on the page.');
#else
        // BC 27: GetField finds it by the extension's id.
        Expect('ext', 'x1');
#endif
        Expect('base', 'error TestFieldNotFound: The field with ID = 766046563 is not found on the page.');
    end;

    // The part's controls: TestPart.GetField by the ids of the ListPart's controls reads the part's row; the host's GetField with
    // those ids, and the part's GetField with the host's ids and the part's repeater, find nothing.
    [Test]
    procedure Card_PartControls()
    var
        Card: TestPage "LT GFI Card";
    begin
        Initialize();
        Card.OpenView();
        Note('part', ReadPart(Card, 1064400143) + '/' + ReadPart(Card, 134725455));
        Note('hostid', ReadPart(Card, 201861513));
        Note('repeater', ReadPart(Card, 992006240));
        Note('onhost', ReadCard(Card, 1064400143));
        Card.Close();
        Expect('part', 'Alpha/R1');
        Expect('hostid', 'error TestFieldNotFound: The field with ID = 201861513 is not found on the page.');
        Expect('repeater', 'error TestFieldNotFound: The field with ID = 992006240 is not found on the page.');
        Expect('onhost', 'error TestFieldNotFound: The field with ID = 1064400143 is not found on the page.');
    end;
    // Fields in a fixed and in a grid, the ids of a cuegroup, a fixed and a grid, and a FactBox part: its id on the host, and
    // TestPart.GetField with the ListPart's ids.
    [Test]
    procedure CueCard_OtherContainers()
    var
        Card: TestPage "LT GFI Cue Card";
    begin
        Initialize();
        Card.OpenView();
        Note('fields', ReadCue(Card, 710836701) + '/' + ReadCue(Card, 373308387));
        Note('cues', ReadCue(Card, 518652348));
        Note('fixed', ReadCue(Card, 923386085));
        Note('grid', ReadCue(Card, 393395371));
        Note('factbox', ReadCue(Card, 345689153));
        Note('facts', ReadFacts(Card, 1064400143) + '/' + ReadFacts(Card, 134725455));
        Card.Close();
        Expect('fields', 'Alpha/Alpha');
        Expect('cues', '');
        Expect('fixed', '');
        Expect('grid', '');
        Expect('factbox', '');
        Expect('facts', 'Alpha/R1');
    end;

    // A Text field in a cuegroup, through GetField and by its name.
    [Test]
    procedure CueCard_CueField()
    var
        Card: TestPage "LT GFI Cue Card";
    begin
        Initialize();
        Card.OpenView();
        Note('byid', ReadCue(Card, 1246435368));
        Note('direct', Card.CueName.Value());
        Card.Close();
        Expect('byid', '0');
        Expect('direct', '0');
    end;
    // The other read-only calls through GetField answer as on the control by its name: the Decimal control, the label and the
    // control bound to a page variable.
    [Test]
    procedure Card_ReadsThroughGetField()
    var
        Card: TestPage "LT GFI Card";
    begin
        Initialize();
        Card.OpenEdit();
        Note('byid', Format(Card.GetField(669412059).Visible()) + '/' + Format(Card.GetField(669412059).Enabled()) + '/' +
          Format(Card.GetField(669412059).Editable()) + '/' + Format(Card.GetField(669412059).AsDecimal()) + '/' +
          Format(Card.GetField(669412059).HideValue()) + '/' + Format(Card.GetField(669412059).ShowMandatory()) + '/' +
          Format(Card.GetField(669412059).ValidationErrorCount()) + '/' + Format(Card.GetField(1397552416).Visible()) + '/' +
          Format(Card.GetField(1921904910).Editable()));
        Note('direct', Format(Card."Unit Price".Visible()) + '/' + Format(Card."Unit Price".Enabled()) + '/' +
          Format(Card."Unit Price".Editable()) + '/' + Format(Card."Unit Price".AsDecimal()) + '/' +
          Format(Card."Unit Price".HideValue()) + '/' + Format(Card."Unit Price".ShowMandatory()) + '/' +
          Format(Card."Unit Price".ValidationErrorCount()) + '/' + Format(Card.InfoLabel.Visible()) + '/' +
          Format(Card.GlobalText.Editable()));
        Card.GetField(669412059).AssertEquals(1.5);
        Card.Close();
        Expect('byid', 'Yes/Yes/Yes/1.5/No/No/0/Yes/Yes');
        Expect('direct', 'Yes/Yes/Yes/1.5/No/No/0/Yes/Yes');
    end;

    // Caption and Visible of what the part control's id gives.
    [Test]
    procedure Card_PartIdCaptionAndVisible()
    var
        Card: TestPage "LT GFI Card";
    begin
        Initialize();
        Card.OpenView();
        Note('part', CardCaption(Card, 2105193259) + '|' + CardVisible(Card, 2105193259));
        Card.Close();
        Expect('part', 'LT GFI Lines Part|Yes');
    end;
    // A base field whose caption a page extension modifies keeps the base page's id; a field the application area hides
    // (#Basic, the field Suite) and an action group are not found.
    [Test]
    procedure ModCard_ModifiedHiddenAndActionGroup()
    var
        Card: TestPage "LT GFI Mod Card";
        Areas: Text;
    begin
        Initialize();
        Areas := ApplicationArea();
        ApplicationArea('#Basic');
        Card.OpenView();
        Note('modified', ReadMod(Card, 1331314946) + '/' + Card.GetField(1331314946).Caption());
        Note('hidden', ReadMod(Card, 651490805));
        Note('group', ReadMod(Card, 298019664));
        Card.Close();
        ApplicationArea(Areas);
        Expect('modified', 'Alpha/Changed Name');
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 651490805 is not found on the page.');
        Expect('group', 'error TestFieldNotFound: The field with ID = 298019664 is not found on the page.');
    end;
    [TryFunction]
    local procedure TryCueTypes(var Card: TestPage "LT GFI Cue Types"; Id: Integer; var Shown: Text)
    begin
        Shown := Card.GetField(Id).Value();
    end;

    local procedure ReadCueTypes(var Card: TestPage "LT GFI Cue Types"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCueTypes(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // A field control in a cuegroup for a field of each type, and a Code and an Integer field in a cuegroup with CuegroupLayout = Wide:
    // its Value by its name, then through GetField by its id.
    [Test]
    procedure CueTypes_ValueByNameAndById()
    var
        Row: Record "LT GFI Cue Row";
        Card: TestPage "LT GFI Cue Types";
    begin
        Initialize();
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.TextWord := 'Alpha';
        Row.TextNumber := '42';
        Row.CodeWord := 'R1';
        Row.CodeNumber := '7';
        Row.IntValue := 5;
        Row.IntZero := 0;
        Row.DecValue := 1.5;
        Row.DecBig := 1234.5;
        Row.BoolValue := true;
        Row.DayValue := DMY2Date(3, 3, 2026);
        Row.BigValue := 77;
        Row.OptValue := Row.OptValue::Beta;
        Row.AtValue := 103000T;
        Row.StampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        Row.GuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        Row.KindValue := Row.KindValue::Beta;
        Row.SpanValue := 90000;
        Row.Insert();
        Card.OpenView();
        Note('TextWord', Card.CueTextWord.Value() + '|' + ReadCueTypes(Card, 674324257));
        Note('TextNumber', Card.CueTextNumber.Value() + '|' + ReadCueTypes(Card, 702274306));
        Note('CodeWord', Card.CueCodeWord.Value() + '|' + ReadCueTypes(Card, 541430713));
        Note('CodeNumber', Card.CueCodeNumber.Value() + '|' + ReadCueTypes(Card, 843379546));
        Note('IntValue', Card.CueIntValue.Value() + '|' + ReadCueTypes(Card, 1094229972));
        Note('IntZero', Card.CueIntZero.Value() + '|' + ReadCueTypes(Card, 1411875605));
        Note('DecValue', Card.CueDecValue.Value() + '|' + ReadCueTypes(Card, 1957540459));
        Note('DecBig', Card.CueDecBig.Value() + '|' + ReadCueTypes(Card, 2039052834));
        Note('BoolValue', Card.CueBoolValue.Value() + '|' + ReadCueTypes(Card, 1490279559));
        Note('DayValue', Card.CueDayValue.Value() + '|' + ReadCueTypes(Card, 772286949));
        Note('BigValue', Card.CueBigValue.Value() + '|' + ReadCueTypes(Card, 166715205));
        Note('OptValue', Card.CueOptValue.Value() + '|' + ReadCueTypes(Card, 1575506972));
        Note('AtValue', Card.CueAtValue.Value() + '|' + ReadCueTypes(Card, 1819569266));
        Note('StampValue', Card.CueStampValue.Value() + '|' + ReadCueTypes(Card, 339305132));
        Note('GuidValue', Card.CueGuidValue.Value() + '|' + ReadCueTypes(Card, 1928044720));
        Note('KindValue', Card.CueKindValue.Value() + '|' + ReadCueTypes(Card, 2059022367));
        Note('SpanValue', Card.CueSpanValue.Value() + '|' + ReadCueTypes(Card, 1714720931));
        Note('WideCodeWord', Card.WideCodeWord.Value() + '|' + ReadCueTypes(Card, 1127485133));
        Note('WideIntValue', Card.WideIntValue.Value() + '|' + ReadCueTypes(Card, 585839752));
        Card.Close();
        Expect('TextWord', '0|0');
        Expect('TextNumber', '0|0');
        Expect('CodeWord', '0|0');
        Expect('CodeNumber', '0|0');
        Expect('IntValue', '5|5');
        Expect('IntZero', '0|0');
        Expect('DecValue', '1.50|1.50');
        Expect('DecBig', '1,234.50|1,234.50');
        Expect('BoolValue', '0|0');
        Expect('DayValue', '0|0');
        Expect('BigValue', '0|0');
        Expect('OptValue', '1|1');
        Expect('AtValue', '0|0');
        Expect('StampValue', '0|0');
        Expect('GuidValue', '0|0');
        Expect('KindValue', '1|1');
        Expect('SpanValue', '0|0');
        Expect('WideCodeWord', '0|0');
        Expect('WideIntValue', '5|5');
    end;

    // The one row of table 97711 the cue tests on the other page kinds read: the values of CueTypes_ValueByNameAndById.
    local procedure SeedCueRow()
    var
        Row: Record "LT GFI Cue Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.TextWord := 'Alpha';
        Row.TextNumber := '42';
        Row.CodeWord := 'R1';
        Row.CodeNumber := '7';
        Row.IntValue := 5;
        Row.IntZero := 0;
        Row.DecValue := 1.5;
        Row.DecBig := 1234.5;
        Row.BoolValue := true;
        Row.DayValue := DMY2Date(3, 3, 2026);
        Row.BigValue := 77;
        Row.OptValue := Row.OptValue::Beta;
        Row.AtValue := 103000T;
        Row.StampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        Row.GuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        Row.KindValue := Row.KindValue::Beta;
        Row.SpanValue := 90000;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryCueCardPart(var Pg: TestPage "LT GFI Cue Part"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadCueCardPart(var Pg: TestPage "LT GFI Cue Part"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCueCardPart(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // The cuegroups of CueTypes_ValueByNameAndById on a CardPart page (97680): each field's Value by its name, then through GetField
    // by its id.
    [Test]
    procedure CueTypesCardPart_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Part";
    begin
        Initialize();
        SeedCueRow();
        Pg.OpenView();
        Note('TextWord', Pg.CueTextWord.Value() + '|' + ReadCueCardPart(Pg, 26977565));
        Note('TextNumber', Pg.CueTextNumber.Value() + '|' + ReadCueCardPart(Pg, 1688402688));
        Note('CodeWord', Pg.CueCodeWord.Value() + '|' + ReadCueCardPart(Pg, 1587224453));
        Note('CodeNumber', Pg.CueCodeNumber.Value() + '|' + ReadCueCardPart(Pg, 717132888));
        Note('IntValue', Pg.CueIntValue.Value() + '|' + ReadCueCardPart(Pg, 1897462670));
        Note('IntZero', Pg.CueIntZero.Value() + '|' + ReadCueCardPart(Pg, 258298535));
        Note('DecValue', Pg.CueDecValue.Value() + '|' + ReadCueCardPart(Pg, 1218698967));
        Note('DecBig', Pg.CueDecBig.Value() + '|' + ReadCueCardPart(Pg, 737049792));
        Note('BoolValue', Pg.CueBoolValue.Value() + '|' + ReadCueCardPart(Pg, 1213531979));
        Note('DayValue', Pg.CueDayValue.Value() + '|' + ReadCueCardPart(Pg, 865399911));
        Note('BigValue', Pg.CueBigValue.Value() + '|' + ReadCueCardPart(Pg, 1009768583));
        Note('OptValue', Pg.CueOptValue.Value() + '|' + ReadCueCardPart(Pg, 1863129850));
        Note('AtValue', Pg.CueAtValue.Value() + '|' + ReadCueCardPart(Pg, 62956608));
        Note('StampValue', Pg.CueStampValue.Value() + '|' + ReadCueCardPart(Pg, 1525930642));
        Note('GuidValue', Pg.CueGuidValue.Value() + '|' + ReadCueCardPart(Pg, 1580321858));
        Note('KindValue', Pg.CueKindValue.Value() + '|' + ReadCueCardPart(Pg, 1381938349));
        Note('SpanValue', Pg.CueSpanValue.Value() + '|' + ReadCueCardPart(Pg, 1624429455));
        Note('WideCodeWord', Pg.WideCodeWord.Value() + '|' + ReadCueCardPart(Pg, 275062239));
        Note('WideIntValue', Pg.WideIntValue.Value() + '|' + ReadCueCardPart(Pg, 2143231722));
        Pg.Close();
        Expect('TextWord', '0|0');
        Expect('TextNumber', '0|0');
        Expect('CodeWord', '0|0');
        Expect('CodeNumber', '0|0');
        Expect('IntValue', '5|5');
        Expect('IntZero', '0|0');
        Expect('DecValue', '1.50|1.50');
        Expect('DecBig', '1,234.50|1,234.50');
        Expect('BoolValue', '0|0');
        Expect('DayValue', '0|0');
        Expect('BigValue', '0|0');
        Expect('OptValue', '1|1');
        Expect('AtValue', '0|0');
        Expect('StampValue', '0|0');
        Expect('GuidValue', '0|0');
        Expect('KindValue', '1|1');
        Expect('SpanValue', '0|0');
        Expect('WideCodeWord', '0|0');
        Expect('WideIntValue', '5|5');
    end;

    [TryFunction]
    local procedure TryCueListPart(var Pg: TestPage "LT GFI Cue List Part"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadCueListPart(var Pg: TestPage "LT GFI Cue List Part"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCueListPart(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // The cuegroups of CueTypes_ValueByNameAndById on a ListPart page (97681): each field's Value by its name, then through GetField
    // by its id.
    [Test]
    procedure CueTypesListPart_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue List Part";
    begin
        Initialize();
        SeedCueRow();
        Pg.OpenView();
        Note('TextWord', Pg.CueTextWord.Value() + '|' + ReadCueListPart(Pg, 1125578228));
        Note('TextNumber', Pg.CueTextNumber.Value() + '|' + ReadCueListPart(Pg, 1123672561));
        Note('CodeWord', Pg.CueCodeWord.Value() + '|' + ReadCueListPart(Pg, 1186723660));
        Note('CodeNumber', Pg.CueCodeNumber.Value() + '|' + ReadCueListPart(Pg, 334073687));
        Note('IntValue', Pg.CueIntValue.Value() + '|' + ReadCueListPart(Pg, 1903534943));
        Note('IntZero', Pg.CueIntZero.Value() + '|' + ReadCueListPart(Pg, 373523854));
        Note('DecValue', Pg.CueDecValue.Value() + '|' + ReadCueListPart(Pg, 139652282));
        Note('DecBig', Pg.CueDecBig.Value() + '|' + ReadCueListPart(Pg, 337577135));
        Note('BoolValue', Pg.CueBoolValue.Value() + '|' + ReadCueListPart(Pg, 1292040146));
        Note('DayValue', Pg.CueDayValue.Value() + '|' + ReadCueListPart(Pg, 1460232392));
        Note('BigValue', Pg.CueBigValue.Value() + '|' + ReadCueListPart(Pg, 633992840));
        Note('OptValue', Pg.CueOptValue.Value() + '|' + ReadCueListPart(Pg, 1194663655));
        Note('AtValue', Pg.CueAtValue.Value() + '|' + ReadCueListPart(Pg, 1530822439));
        Note('StampValue', Pg.CueStampValue.Value() + '|' + ReadCueListPart(Pg, 859439775));
        Note('GuidValue', Pg.CueGuidValue.Value() + '|' + ReadCueListPart(Pg, 1989317605));
        Note('KindValue', Pg.CueKindValue.Value() + '|' + ReadCueListPart(Pg, 817846844));
        Note('SpanValue', Pg.CueSpanValue.Value() + '|' + ReadCueListPart(Pg, 945837176));
        Note('WideCodeWord', Pg.WideCodeWord.Value() + '|' + ReadCueListPart(Pg, 1297950792));
        Note('WideIntValue', Pg.WideIntValue.Value() + '|' + ReadCueListPart(Pg, 259042531));
        Pg.Close();
        Expect('TextWord', '0|0');
        Expect('TextNumber', '0|0');
        Expect('CodeWord', '0|0');
        Expect('CodeNumber', '0|0');
        Expect('IntValue', '5|5');
        Expect('IntZero', '0|0');
        Expect('DecValue', '1.50|1.50');
        Expect('DecBig', '1,234.50|1,234.50');
        Expect('BoolValue', '0|0');
        Expect('DayValue', '0|0');
        Expect('BigValue', '0|0');
        Expect('OptValue', '1|1');
        Expect('AtValue', '0|0');
        Expect('StampValue', '0|0');
        Expect('GuidValue', '0|0');
        Expect('KindValue', '1|1');
        Expect('SpanValue', '0|0');
        Expect('WideCodeWord', '0|0');
        Expect('WideIntValue', '5|5');
    end;

    [TryFunction]
    local procedure TryCueList(var Pg: TestPage "LT GFI Cue List"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadCueList(var Pg: TestPage "LT GFI Cue List"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCueList(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // The cuegroups of CueTypes_ValueByNameAndById on a List page (97682): each field's Value by its name, then through GetField
    // by its id.
    [Test]
    procedure CueTypesList_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue List";
    begin
        Initialize();
        SeedCueRow();
        Pg.OpenView();
        Note('TextWord', Pg.CueTextWord.Value() + '|' + ReadCueList(Pg, 1282578369));
        Note('TextNumber', Pg.CueTextNumber.Value() + '|' + ReadCueList(Pg, 764471650));
        Note('CodeWord', Pg.CueCodeWord.Value() + '|' + ReadCueList(Pg, 2082555225));
        Note('CodeNumber', Pg.CueCodeNumber.Value() + '|' + ReadCueList(Pg, 883022266));
        Note('IntValue', Pg.CueIntValue.Value() + '|' + ReadCueList(Pg, 1610916340));
        Note('IntZero', Pg.CueIntZero.Value() + '|' + ReadCueList(Pg, 1841691339));
        Note('DecValue', Pg.CueDecValue.Value() + '|' + ReadCueList(Pg, 1277752971));
        Note('DecBig', Pg.CueDecBig.Value() + '|' + ReadCueList(Pg, 589548286));
        Note('BoolValue', Pg.CueBoolValue.Value() + '|' + ReadCueList(Pg, 525456793));
        Note('DayValue', Pg.CueDayValue.Value() + '|' + ReadCueList(Pg, 730154107));
        Note('BigValue', Pg.CueBigValue.Value() + '|' + ReadCueList(Pg, 554648987));
        Note('OptValue', Pg.CueOptValue.Value() + '|' + ReadCueList(Pg, 1956933316));
        Note('AtValue', Pg.CueAtValue.Value() + '|' + ReadCueList(Pg, 809468946));
        Note('StampValue', Pg.CueStampValue.Value() + '|' + ReadCueList(Pg, 2026829964));
        Note('GuidValue', Pg.CueGuidValue.Value() + '|' + ReadCueList(Pg, 1833458896));
        Note('KindValue', Pg.CueKindValue.Value() + '|' + ReadCueList(Pg, 83400383));
        Note('SpanValue', Pg.CueSpanValue.Value() + '|' + ReadCueList(Pg, 244366781));
        Note('WideCodeWord', Pg.WideCodeWord.Value() + '|' + ReadCueList(Pg, 66349907));
        Note('WideIntValue', Pg.WideIntValue.Value() + '|' + ReadCueList(Pg, 1309032344));
        Pg.Close();
        Expect('TextWord', '0|0');
        Expect('TextNumber', '0|0');
        Expect('CodeWord', '0|0');
        Expect('CodeNumber', '0|0');
        Expect('IntValue', '5|5');
        Expect('IntZero', '0|0');
        Expect('DecValue', '1.50|1.50');
        Expect('DecBig', '1,234.50|1,234.50');
        Expect('BoolValue', '0|0');
        Expect('DayValue', '0|0');
        Expect('BigValue', '0|0');
        Expect('OptValue', '1|1');
        Expect('AtValue', '0|0');
        Expect('StampValue', '0|0');
        Expect('GuidValue', '0|0');
        Expect('KindValue', '1|1');
        Expect('SpanValue', '0|0');
        Expect('WideCodeWord', '0|0');
        Expect('WideIntValue', '5|5');
    end;

    [TryFunction]
    local procedure TryCueRoleCenter(var Pg: TestPage "LT GFI Cue Role"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadCueRoleCenter(var Pg: TestPage "LT GFI Cue Role"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCueRoleCenter(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryCueRoleByName(var Pg: TestPage "LT GFI Cue Role"; Wide: Boolean; var Shown: Text)
    begin
        if Wide then
            Shown := Pg.WideIntValue.Value()
        else
            Shown := Pg.CueTextWord.Value();
    end;

    local procedure ReadCueRoleByName(var Pg: TestPage "LT GFI Cue Role"; Wide: Boolean): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCueRoleByName(Pg, Wide, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // The cuegroups of CueTypes_ValueByNameAndById on a RoleCenter page (97683): the Text field of the cuegroup and the Integer
    // field of the wide one, by its name and through GetField by its id.
    [Test]
    procedure CueTypesRoleCenter_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Role";
    begin
        Initialize();
        SeedCueRow();
        Pg.OpenView();
        Note('TextWord', ReadCueRoleByName(Pg, false) + '|' + ReadCueRoleCenter(Pg, 110307410));
        Note('WideIntValue', ReadCueRoleByName(Pg, true) + '|' + ReadCueRoleCenter(Pg, 1211919791));
        Pg.Close();
        Expect('TextWord', 'error TestFieldNotFound: The field with ID = 110307410 is not found on the page.|error TestFieldNotFound: The field with ID = 110307410 is not found on the page.');
        Expect('WideIntValue', 'error TestFieldNotFound: The field with ID = 1211919791 is not found on the page.|error TestFieldNotFound: The field with ID = 1211919791 is not found on the page.');
    end;

    [TryFunction]
    local procedure TryGetCardField(var Card: TestPage "LT GFI Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Format(Card.GetField(Id).Visible()) + '/' + Card.GetField(Id).Caption();
    end;

    [TryFunction]
    local procedure TryGetModField(var Card: TestPage "LT GFI Mod Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Format(Card.GetField(Id).Visible()) + '/' + Card.GetField(Id).Caption();
    end;

    local procedure GetCardFieldAlone(var Card: TestPage "LT GFI Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryGetCardField(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    local procedure GetModFieldAlone(var Card: TestPage "LT GFI Mod Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryGetModField(Card, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // GetField with Visible() and Caption() instead of Value() on what it gives (the compiler wants its return value used), on the
    // ids of the hidden fields of Card_HiddenControls (Visible = false, and in a group with Visible = false), of the field the
    // application area hides on page 97709, and of a visible field: which call raises.
    [Test]
    procedure Card_HiddenControls_VisibleAndCaption()
    var
        Card: TestPage "LT GFI Card";
        ModCard: TestPage "LT GFI Mod Card";
        Areas: Text;
    begin
        Initialize();
        Card.OpenView();
        Note('hidden', GetCardFieldAlone(Card, 1811926571));
        Note('ingroup', GetCardFieldAlone(Card, 621122018));
        Note('visible', GetCardFieldAlone(Card, 201861513));
        Card.Close();
        Areas := ApplicationArea();
        ApplicationArea('#Basic');
        ModCard.OpenView();
        Note('appareahidden', GetModFieldAlone(ModCard, 651490805));
        ModCard.Close();
        ApplicationArea(Areas);
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 1811926571 is not found on the page.');
        Expect('ingroup', 'error TestFieldNotFound: The field with ID = 621122018 is not found on the page.');
        Expect('visible', 'Yes/Name');
        Expect('appareahidden', 'error TestFieldNotFound: The field with ID = 651490805 is not found on the page.');
    end;

    [TryFunction]
    local procedure TryDoc(var Doc: TestPage "LT GFI Doc"; Id: Integer; var Shown: Text)
    begin
        Shown := Doc.GetField(Id).Value();
    end;

    local procedure ReadDoc(var Doc: TestPage "LT GFI Doc"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryDoc(Doc, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // A Document page (97684): GetField by the ids of its field controls, on R1 then R2.
    [Test]
    procedure Document_GetFieldByControlId()
    var
        Doc: TestPage "LT GFI Doc";
    begin
        Initialize();
        Doc.OpenView();
        Doc.First();
        Note('first', ReadDoc(Doc, 723944874) + '/' + ReadDoc(Doc, 2139865318));
        Doc.Next();
        Note('next', ReadDoc(Doc, 723944874) + '/' + ReadDoc(Doc, 2139865318));
        Doc.Close();
        Expect('first', 'R1/Alpha');
        Expect('next', 'R2/Beta');
    end;
}

table 97711 "LT GFI Cue Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; TextWord; Text[30]) { }
        field(3; TextNumber; Text[30]) { }
        field(4; CodeWord; Code[20]) { }
        field(5; CodeNumber; Code[20]) { }
        field(6; IntValue; Integer) { }
        field(7; IntZero; Integer) { }
        field(8; DecValue; Decimal) { }
        field(9; DecBig; Decimal) { }
        field(10; BoolValue; Boolean) { }
        field(11; DayValue; Date) { }
        field(12; BigValue; BigInteger) { }
        field(13; OptValue; Option) { OptionMembers = Alpha,Beta,Gamma; }
        field(14; AtValue; Time) { }
        field(15; StampValue; DateTime) { }
        field(16; GuidValue; Guid) { }
        field(17; KindValue; Enum "LT GFI Cue Kind") { }
        field(18; SpanValue; Duration) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 97712 "LT GFI Cue Types"
{
    PageType = Card;
    SourceTable = "LT GFI Cue Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(CueTextWord; Rec.TextWord) { }
                field(CueTextNumber; Rec.TextNumber) { }
                field(CueCodeWord; Rec.CodeWord) { }
                field(CueCodeNumber; Rec.CodeNumber) { }
                field(CueIntValue; Rec.IntValue) { }
                field(CueIntZero; Rec.IntZero) { }
                field(CueDecValue; Rec.DecValue) { }
                field(CueDecBig; Rec.DecBig) { }
                field(CueBoolValue; Rec.BoolValue) { }
                field(CueDayValue; Rec.DayValue) { }
                field(CueBigValue; Rec.BigValue) { }
                field(CueOptValue; Rec.OptValue) { }
                field(CueAtValue; Rec.AtValue) { }
                field(CueStampValue; Rec.StampValue) { }
                field(CueGuidValue; Rec.GuidValue) { }
                field(CueKindValue; Rec.KindValue) { }
                field(CueSpanValue; Rec.SpanValue) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideCodeWord; Rec.CodeWord) { }
                field(WideIntValue; Rec.IntValue) { }
            }
        }
    }
}

enum 97713 "LT GFI Cue Kind"
{
    Extensible = false;

    value(0; Alpha) { }
    value(1; Beta) { }
}

// The cuegroups of page 97712 on a CardPart page.
page 97680 "LT GFI Cue Part"
{
    PageType = CardPart;
    SourceTable = "LT GFI Cue Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(CueTextWord; Rec.TextWord) { }
                field(CueTextNumber; Rec.TextNumber) { }
                field(CueCodeWord; Rec.CodeWord) { }
                field(CueCodeNumber; Rec.CodeNumber) { }
                field(CueIntValue; Rec.IntValue) { }
                field(CueIntZero; Rec.IntZero) { }
                field(CueDecValue; Rec.DecValue) { }
                field(CueDecBig; Rec.DecBig) { }
                field(CueBoolValue; Rec.BoolValue) { }
                field(CueDayValue; Rec.DayValue) { }
                field(CueBigValue; Rec.BigValue) { }
                field(CueOptValue; Rec.OptValue) { }
                field(CueAtValue; Rec.AtValue) { }
                field(CueStampValue; Rec.StampValue) { }
                field(CueGuidValue; Rec.GuidValue) { }
                field(CueKindValue; Rec.KindValue) { }
                field(CueSpanValue; Rec.SpanValue) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideCodeWord; Rec.CodeWord) { }
                field(WideIntValue; Rec.IntValue) { }
            }
        }
    }
}

// The cuegroups of page 97712 on a ListPart page, after a repeater over the rows.
page 97681 "LT GFI Cue List Part"
{
    PageType = ListPart;
    SourceTable = "LT GFI Cue Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."No.") { }
            }
            cuegroup(Cues)
            {
                field(CueTextWord; Rec.TextWord) { }
                field(CueTextNumber; Rec.TextNumber) { }
                field(CueCodeWord; Rec.CodeWord) { }
                field(CueCodeNumber; Rec.CodeNumber) { }
                field(CueIntValue; Rec.IntValue) { }
                field(CueIntZero; Rec.IntZero) { }
                field(CueDecValue; Rec.DecValue) { }
                field(CueDecBig; Rec.DecBig) { }
                field(CueBoolValue; Rec.BoolValue) { }
                field(CueDayValue; Rec.DayValue) { }
                field(CueBigValue; Rec.BigValue) { }
                field(CueOptValue; Rec.OptValue) { }
                field(CueAtValue; Rec.AtValue) { }
                field(CueStampValue; Rec.StampValue) { }
                field(CueGuidValue; Rec.GuidValue) { }
                field(CueKindValue; Rec.KindValue) { }
                field(CueSpanValue; Rec.SpanValue) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideCodeWord; Rec.CodeWord) { }
                field(WideIntValue; Rec.IntValue) { }
            }
        }
    }
}

// The cuegroups of page 97712 on a List page, after a repeater over the rows.
page 97682 "LT GFI Cue List"
{
    PageType = List;
    SourceTable = "LT GFI Cue Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."No.") { }
            }
            cuegroup(Cues)
            {
                field(CueTextWord; Rec.TextWord) { }
                field(CueTextNumber; Rec.TextNumber) { }
                field(CueCodeWord; Rec.CodeWord) { }
                field(CueCodeNumber; Rec.CodeNumber) { }
                field(CueIntValue; Rec.IntValue) { }
                field(CueIntZero; Rec.IntZero) { }
                field(CueDecValue; Rec.DecValue) { }
                field(CueDecBig; Rec.DecBig) { }
                field(CueBoolValue; Rec.BoolValue) { }
                field(CueDayValue; Rec.DayValue) { }
                field(CueBigValue; Rec.BigValue) { }
                field(CueOptValue; Rec.OptValue) { }
                field(CueAtValue; Rec.AtValue) { }
                field(CueStampValue; Rec.StampValue) { }
                field(CueGuidValue; Rec.GuidValue) { }
                field(CueKindValue; Rec.KindValue) { }
                field(CueSpanValue; Rec.SpanValue) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideCodeWord; Rec.CodeWord) { }
                field(WideIntValue; Rec.IntValue) { }
            }
        }
    }
}

// The cuegroups of page 97712 on a RoleCenter page.
page 97683 "LT GFI Cue Role"
{
    PageType = RoleCenter;
    SourceTable = "LT GFI Cue Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(CueTextWord; Rec.TextWord) { }
                field(CueTextNumber; Rec.TextNumber) { }
                field(CueCodeWord; Rec.CodeWord) { }
                field(CueCodeNumber; Rec.CodeNumber) { }
                field(CueIntValue; Rec.IntValue) { }
                field(CueIntZero; Rec.IntZero) { }
                field(CueDecValue; Rec.DecValue) { }
                field(CueDecBig; Rec.DecBig) { }
                field(CueBoolValue; Rec.BoolValue) { }
                field(CueDayValue; Rec.DayValue) { }
                field(CueBigValue; Rec.BigValue) { }
                field(CueOptValue; Rec.OptValue) { }
                field(CueAtValue; Rec.AtValue) { }
                field(CueStampValue; Rec.StampValue) { }
                field(CueGuidValue; Rec.GuidValue) { }
                field(CueKindValue; Rec.KindValue) { }
                field(CueSpanValue; Rec.SpanValue) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideCodeWord; Rec.CodeWord) { }
                field(WideIntValue; Rec.IntValue) { }
            }
        }
    }
}

// A Document page with the issue's two fields.
page 97684 "LT GFI Doc"
{
    PageType = Document;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

// GetField with an id that is on no page, on the page kinds the cells above do not open (al-runner issue 8887): a Worksheet, a
// ListPlus, a CardPart a TestPart shows, and a page without PageType.

page 97685 "LT GFI Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 97686 "LT GFI ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 97687 "LT GFI Card Part"
{
    PageType = CardPart;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 97688 "LT GFI Part Host"
{
    PageType = Card;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Part; "LT GFI Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }
}

page 97689 "LT GFI No Type"
{
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 97691 "LT GFI Missing Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT GFI Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Name := 'Alpha';
        Row.Insert();
        Commit();
        Clear(Seen);
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryWorksheet(var Pg: TestPage "LT GFI Worksheet"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryListPlus(var Pg: TestPage "LT GFI ListPlus"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryPart(var Pg: TestPage "LT GFI Part Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Part.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryNoType(var Pg: TestPage "LT GFI No Type"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    // A Worksheet: GetField(1), an id on no page.
    [Test]
    procedure Worksheet_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI Worksheet";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        if TryWorksheet(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A ListPlus.
    [Test]
    procedure ListPlus_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI ListPlus";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        if TryListPlus(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A CardPart the host's TestPart shows: GetField on the TestPart.
    [Test]
    procedure CardPartOfHost_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI Part Host";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        if TryPart(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A page without PageType.
    [Test]
    procedure NoPageType_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI No Type";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        if TryNoType(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    [TryFunction]
    local procedure TryRoleCenter(var Pg: TestPage "LT GFI Role Center"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryNavigatePage(var Pg: TestPage "LT GFI Navigate"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryStandardDialog(var Pg: TestPage "LT GFI Dialog"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryConfirmationDialog(var Pg: TestPage "LT GFI Confirm"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    [TryFunction]
    local procedure TryHeadlinePart(var Pg: TestPage "LT GFI Headline"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    // A RoleCenter.
    [Test]
    procedure RoleCenter_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI Role Center";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        if TryRoleCenter(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A NavigatePage.
    [Test]
    procedure NavigatePage_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI Navigate";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        if TryNavigatePage(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A StandardDialog.
    [Test]
    procedure StandardDialog_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI Dialog";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        if TryStandardDialog(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A ConfirmationDialog.
    [Test]
    procedure ConfirmationDialog_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI Confirm";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        if TryConfirmationDialog(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A HeadlinePart.
    [Test]
    procedure HeadlinePart_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI Headline";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        if TryHeadlinePart(Pg, 1, Shown) then
            Note('missing', 'found ' + Shown)
        else
            Note('missing', Failure());
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;
}

// The other page kinds a TestPage opens, for GetField with an id that is on no page (al-runner issue 8887).

page 97690 "LT GFI Role Center"
{
    PageType = RoleCenter;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(RoleCenter)
        {
            part(Part; "LT GFI Card Part") { ApplicationArea = All; }
        }
    }
}

page 97695 "LT GFI Navigate"
{
    PageType = NavigatePage;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 97696 "LT GFI Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Title; Title) { ApplicationArea = All; }
            }
        }
    }

    var
        Title: Text;
}

page 97700 "LT GFI Confirm"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 97699 "LT GFI Headline"
{
    PageType = HeadlinePart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Title; Title) { ApplicationArea = All; }
            }
        }
    }

    var
        Title: Text;
}

// The cuegroups of page 97712 on a Document page (97734), and of the CardPart 97680 read through a Card that shows it as a part
// (97735); a DateFormula field in a cuegroup and a Boolean field in a cuegroup with CuegroupLayout = Wide on a Card (97736).
page 97734 "LT GFI Cue Doc"
{
    PageType = Document;
    SourceTable = "LT GFI Cue Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(CueTextWord; Rec.TextWord) { }
                field(CueTextNumber; Rec.TextNumber) { }
                field(CueCodeWord; Rec.CodeWord) { }
                field(CueCodeNumber; Rec.CodeNumber) { }
                field(CueIntValue; Rec.IntValue) { }
                field(CueIntZero; Rec.IntZero) { }
                field(CueDecValue; Rec.DecValue) { }
                field(CueDecBig; Rec.DecBig) { }
                field(CueBoolValue; Rec.BoolValue) { }
                field(CueDayValue; Rec.DayValue) { }
                field(CueBigValue; Rec.BigValue) { }
                field(CueOptValue; Rec.OptValue) { }
                field(CueAtValue; Rec.AtValue) { }
                field(CueStampValue; Rec.StampValue) { }
                field(CueGuidValue; Rec.GuidValue) { }
                field(CueKindValue; Rec.KindValue) { }
                field(CueSpanValue; Rec.SpanValue) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideCodeWord; Rec.CodeWord) { }
                field(WideIntValue; Rec.IntValue) { }
            }
        }
    }
}

page 97735 "LT GFI Cue Part Host"
{
    PageType = Card;
    SourceTable = "LT GFI Cue Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            part(CuePart; "LT GFI Cue Part")
            {
                SubPageLink = "No." = field("No.");
            }
        }
    }
}

table 97735 "LT GFI Cue Extra Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; FormulaValue; DateFormula) { }
        field(3; FlagValue; Boolean) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 97736 "LT GFI Cue Extra"
{
    PageType = Card;
    SourceTable = "LT GFI Cue Extra Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(CueFormulaValue; Rec.FormulaValue) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideFlagValue; Rec.FlagValue) { }
            }
        }
    }
}

codeunit 97734 "LT GFI Cue More Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT GFI Cue Row";
        Extra: Record "LT GFI Cue Extra Row";
    begin
        Row.DeleteAll();
        Extra.DeleteAll();
        Extra."No." := 'R1';
        Evaluate(Extra.FormulaValue, '<1D>');
        Extra.FlagValue := true;
        Extra.Insert();
        Commit();
        Clear(Seen);
    end;

    local procedure SeedCueRow()
    var
        Row: Record "LT GFI Cue Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.TextWord := 'Alpha';
        Row.TextNumber := '42';
        Row.CodeWord := 'R1';
        Row.CodeNumber := '7';
        Row.IntValue := 5;
        Row.IntZero := 0;
        Row.DecValue := 1.5;
        Row.DecBig := 1234.5;
        Row.BoolValue := true;
        Row.DayValue := DMY2Date(3, 3, 2026);
        Row.BigValue := 77;
        Row.OptValue := Row.OptValue::Beta;
        Row.AtValue := 103000T;
        Row.StampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        Row.GuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        Row.KindValue := Row.KindValue::Beta;
        Row.SpanValue := 90000;
        Row.Insert();
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryDoc(var Pg: TestPage "LT GFI Cue Doc"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadDoc(var Pg: TestPage "LT GFI Cue Doc"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryDoc(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryExtra(var Pg: TestPage "LT GFI Cue Extra"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadExtra(var Pg: TestPage "LT GFI Cue Extra"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryExtra(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // The cuegroups of CueTypes_ValueByNameAndById on a Document page: each field's Value by its name, then through GetField by
    // its id.
    [Test]
    procedure CueTypesDocument_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Doc";
    begin
        Initialize();
        SeedCueRow();
        Pg.OpenView();
        Note('CueTextWord', Pg.CueTextWord.Value() + '|' + ReadDoc(Pg, 774306315));
        Note('CueTextNumber', Pg.CueTextNumber.Value() + '|' + ReadDoc(Pg, 1173125942));
        Note('CueCodeWord', Pg.CueCodeWord.Value() + '|' + ReadDoc(Pg, 1605813843));
        Note('CueCodeNumber', Pg.CueCodeNumber.Value() + '|' + ReadDoc(Pg, 1682521106));
        Note('CueIntValue', Pg.CueIntValue.Value() + '|' + ReadDoc(Pg, 1446471016));
        Note('CueIntZero', Pg.CueIntZero.Value() + '|' + ReadDoc(Pg, 1555023967));
        Note('CueDecValue', Pg.CueDecValue.Value() + '|' + ReadDoc(Pg, 928580449));
        Note('CueDecBig', Pg.CueDecBig.Value() + '|' + ReadDoc(Pg, 382669622));
        Note('CueBoolValue', Pg.CueBoolValue.Value() + '|' + ReadDoc(Pg, 671714541));
        Note('CueDayValue', Pg.CueDayValue.Value() + '|' + ReadDoc(Pg, 1733444401));
        Note('CueBigValue', Pg.CueBigValue.Value() + '|' + ReadDoc(Pg, 2012819407));
        Note('CueOptValue', Pg.CueOptValue.Value() + '|' + ReadDoc(Pg, 1432903760));
        Note('CueAtValue', Pg.CueAtValue.Value() + '|' + ReadDoc(Pg, 1712542342));
        Note('CueStampValue', Pg.CueStampValue.Value() + '|' + ReadDoc(Pg, 761028584));
        Note('CueGuidValue', Pg.CueGuidValue.Value() + '|' + ReadDoc(Pg, 25729340));
        Note('CueKindValue', Pg.CueKindValue.Value() + '|' + ReadDoc(Pg, 1342154251));
        Note('CueSpanValue', Pg.CueSpanValue.Value() + '|' + ReadDoc(Pg, 227380503));
        Note('WideCodeWord', Pg.WideCodeWord.Value() + '|' + ReadDoc(Pg, 140578137));
        Note('WideIntValue', Pg.WideIntValue.Value() + '|' + ReadDoc(Pg, 331060748));
        Pg.Close();
        Expect('CueTextWord', '0|0');
        Expect('CueTextNumber', '0|0');
        Expect('CueCodeWord', '0|0');
        Expect('CueCodeNumber', '0|0');
        Expect('CueIntValue', '5|5');
        Expect('CueIntZero', '0|0');
        Expect('CueDecValue', '1.50|1.50');
        Expect('CueDecBig', '1,234.50|1,234.50');
        Expect('CueBoolValue', '0|0');
        Expect('CueDayValue', '0|0');
        Expect('CueBigValue', '0|0');
        Expect('CueOptValue', '1|1');
        Expect('CueAtValue', '0|0');
        Expect('CueStampValue', '0|0');
        Expect('CueGuidValue', '0|0');
        Expect('CueKindValue', '1|1');
        Expect('CueSpanValue', '0|0');
        Expect('WideCodeWord', '0|0');
        Expect('WideIntValue', '5|5');
    end;

    // The same cuegroups on the CardPart 97680, read through the Card 97735 that shows it: each field's Value by its name.
    [Test]
    procedure CueTypesPartThroughHost_ValueByName()
    var
        Host: TestPage "LT GFI Cue Part Host";
    begin
        Initialize();
        SeedCueRow();
        Host.OpenView();
        Note('CueTextWord', Host.CuePart.CueTextWord.Value());
        Note('CueTextNumber', Host.CuePart.CueTextNumber.Value());
        Note('CueCodeWord', Host.CuePart.CueCodeWord.Value());
        Note('CueCodeNumber', Host.CuePart.CueCodeNumber.Value());
        Note('CueIntValue', Host.CuePart.CueIntValue.Value());
        Note('CueIntZero', Host.CuePart.CueIntZero.Value());
        Note('CueDecValue', Host.CuePart.CueDecValue.Value());
        Note('CueDecBig', Host.CuePart.CueDecBig.Value());
        Note('CueBoolValue', Host.CuePart.CueBoolValue.Value());
        Note('CueDayValue', Host.CuePart.CueDayValue.Value());
        Note('CueBigValue', Host.CuePart.CueBigValue.Value());
        Note('CueOptValue', Host.CuePart.CueOptValue.Value());
        Note('CueAtValue', Host.CuePart.CueAtValue.Value());
        Note('CueStampValue', Host.CuePart.CueStampValue.Value());
        Note('CueGuidValue', Host.CuePart.CueGuidValue.Value());
        Note('CueKindValue', Host.CuePart.CueKindValue.Value());
        Note('CueSpanValue', Host.CuePart.CueSpanValue.Value());
        Note('WideCodeWord', Host.CuePart.WideCodeWord.Value());
        Note('WideIntValue', Host.CuePart.WideIntValue.Value());
        Host.Close();
        Expect('CueTextWord', '0');
        Expect('CueTextNumber', '0');
        Expect('CueCodeWord', '0');
        Expect('CueCodeNumber', '0');
        Expect('CueIntValue', '5');
        Expect('CueIntZero', '0');
        Expect('CueDecValue', '1.50');
        Expect('CueDecBig', '1,234.50');
        Expect('CueBoolValue', '0');
        Expect('CueDayValue', '0');
        Expect('CueBigValue', '0');
        Expect('CueOptValue', '1');
        Expect('CueAtValue', '0');
        Expect('CueStampValue', '0');
        Expect('CueGuidValue', '0');
        Expect('CueKindValue', '1');
        Expect('CueSpanValue', '0');
        Expect('WideCodeWord', '0');
        Expect('WideIntValue', '5');
    end;

    // A DateFormula field in a cuegroup and a Boolean field in a wide cuegroup on a Card: by name, then through GetField by id.
    [Test]
    procedure CueDateFormulaAndWideBoolean_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Extra";
    begin
        Initialize();
        Pg.OpenView();
        Note('FormulaValue', Pg.CueFormulaValue.Value() + '|' + ReadExtra(Pg, 1631619223));
        Note('WideFlagValue', Pg.WideFlagValue.Value() + '|' + ReadExtra(Pg, 1182527305));
        Pg.Close();
        Expect('FormulaValue', '0|0');
        Expect('WideFlagValue', '0|0');
    end;
}

// The ids around the other page kinds (al-runner issue 8887, review of the runner's pull request 8902): an action, an action
// group and a page extension's field on a Worksheet, a host control's id through the TestPart of a CardPart, the CardPart a
// RoleCenter shows, a missing id on an API page, a PromptDialog, a ReportPreview and a ReportProcessingOnly page, and a control's
// own id on a Worksheet, a ListPlus and a CardPart a TestPart shows.
page 97737 "LT GFI Action Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act1)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
            group(ActGroup)
            {
                action(Act2)
                {
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                    end;
                }
            }
        }
    }
}

pageextension 97738 "LT GFI Action Sheet Ext" extends "LT GFI Action Sheet"
{
    layout
    {
        addlast(Lines)
        {
            field(ExtNote; Rec.Note) { ApplicationArea = All; }
        }
    }
}

page 97739 "LT GFI Api"
{
    PageType = API;
    APIPublisher = 'ltcorpus';
    APIGroup = 'gfi';
    APIVersion = 'v1.0';
    EntityName = 'gfiRow';
    EntitySetName = 'gfiRows';
    SourceTable = "LT GFI Row";
    DelayedInsert = true;
    ODataKeyFields = SystemId;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(name; Rec.Name) { }
            }
        }
    }
}

page 97740 "LT GFI Prompt"
{
    PageType = PromptDialog;
    Extensible = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Prompt)
        {
            field(Input; InputText) { ApplicationArea = All; }
        }
        area(Content)
        {
            field(Output; OutputText) { ApplicationArea = All; }
        }
    }

    var
        InputText: Text;
        OutputText: Text;
}

page 97741 "LT GFI Report Preview"
{
    PageType = ReportPreview;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 97742 "LT GFI Processing Only"
{
    PageType = ReportProcessingOnly;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 97737 "LT GFI Kinds Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT GFI Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Name := 'Alpha';
        Row.Note := 'n1';
        Row.Insert();
        Commit();
        Clear(Seen);
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrySheet(var Pg: TestPage "LT GFI Action Sheet"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadSheet(var Pg: TestPage "LT GFI Action Sheet"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySheet(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryApi(var Pg: TestPage "LT GFI Api"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadApi(var Pg: TestPage "LT GFI Api"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryApi(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryPrompt(var Pg: TestPage "LT GFI Prompt"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadPrompt(var Pg: TestPage "LT GFI Prompt"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryPrompt(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryPreview(var Pg: TestPage "LT GFI Report Preview"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadPreview(var Pg: TestPage "LT GFI Report Preview"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryPreview(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryOnly(var Pg: TestPage "LT GFI Processing Only"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadOnly(var Pg: TestPage "LT GFI Processing Only"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryOnly(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryHost(var Pg: TestPage "LT GFI Part Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Part.GetField(Id).Value();
    end;

    local procedure ReadHost(var Pg: TestPage "LT GFI Part Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryHost(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryRole(var Pg: TestPage "LT GFI Role Center"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Part.GetField(Id).Value();
    end;

    local procedure ReadRole(var Pg: TestPage "LT GFI Role Center"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryRole(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryWork(var Pg: TestPage "LT GFI Worksheet"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadWork(var Pg: TestPage "LT GFI Worksheet"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryWork(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryPlus(var Pg: TestPage "LT GFI ListPlus"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadPlus(var Pg: TestPage "LT GFI ListPlus"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryPlus(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    // A Worksheet: the ids of an action, an action group and an action in it.
    [Test]
    procedure Worksheet_GetFieldActionIds_NotFound()
    var
        Pg: TestPage "LT GFI Action Sheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('action', ReadSheet(Pg, 1754972975));
        Note('group', ReadSheet(Pg, 1979372073));
        Note('inner', ReadSheet(Pg, 158116876));
        Pg.Close();
        Expect('action', 'error TestFieldNotFound: The field with ID = 1754972975 is not found on the page.');
        Expect('group', 'error TestFieldNotFound: The field with ID = 1979372073 is not found on the page.');
        Expect('inner', 'error TestFieldNotFound: The field with ID = 158116876 is not found on the page.');
    end;

    // A Worksheet: a page extension's field by the base page's id and by the extension's id.
    [Test]
    procedure Worksheet_GetFieldExtensionFieldIds()
    var
        Pg: TestPage "LT GFI Action Sheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('base', ReadSheet(Pg, 2109999191));
        Note('ext', ReadSheet(Pg, 853341002));
        Pg.Close();
        Expect('base', 'error TestFieldNotFound: The field with ID = 2109999191 is not found on the page.');
        Expect('ext', 'found n1');
    end;

    // The CardPart a Card shows: GetField on the TestPart with the id of the host's own Name control.
    [Test]
    procedure CardPartOfHost_GetFieldHostControlId_NotFound()
    var
        Pg: TestPage "LT GFI Part Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('host', ReadHost(Pg, 1524274214));
        Pg.Close();
        Expect('host', 'error TestFieldNotFound: The field with ID = 1524274214 is not found on the page.');
    end;

    // The CardPart a RoleCenter shows: GetField(1) on the TestPart.
    [Test]
    procedure RoleCenterPart_GetFieldMissingId_NotFound()
    var
        Pg: TestPage "LT GFI Role Center";
    begin
        Initialize();
        Pg.OpenView();
        Note('missing', ReadRole(Pg, 1));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // An API page.
    [Test]
    procedure Api_GetFieldMissingId()
    var
        Pg: TestPage "LT GFI Api";
    begin
        Initialize();
        Pg.OpenView();
        Note('missing', ReadApi(Pg, 1));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A PromptDialog.
    [Test]
    procedure PromptDialog_GetFieldMissingId()
    var
        Pg: TestPage "LT GFI Prompt";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('missing', ReadPrompt(Pg, 1));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A ReportPreview page. BC 27 and 28 raise on its open; BC 29 opens it.
    [Test]
    procedure ReportPreview_GetFieldMissingId()
    var
        Pg: TestPage "LT GFI Report Preview";
    begin
        Initialize();
#if BC27PLUS and not BC29PLUS
        // BC 27 and 28: the open raises, so GetField is never reached.
        asserterror Pg.OpenEdit();
        Note('open', GetLastErrorText());
        Expect('open', 'The identifier ''ReportLayoutFormat'' could not be found.');
#else
        Pg.OpenEdit();
        Note('missing', ReadPreview(Pg, 1));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
#endif
    end;

    // A ReportProcessingOnly page.
    [Test]
    procedure ReportProcessingOnly_GetFieldMissingId()
    var
        Pg: TestPage "LT GFI Processing Only";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('missing', ReadOnly(Pg, 1));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1 is not found on the page.');
    end;

    // A control's own id: the Name control of the Worksheet 97685.
    [Test]
    procedure Worksheet_GetFieldOwnId()
    var
        Pg: TestPage "LT GFI Worksheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('own', ReadWork(Pg, 2044414625));
        Pg.Close();
        Expect('own', 'found Alpha');
    end;

    // The Name control of the ListPlus 97686.
    [Test]
    procedure ListPlus_GetFieldOwnId()
    var
        Pg: TestPage "LT GFI ListPlus";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('own', ReadPlus(Pg, 1633031500));
        Pg.Close();
        Expect('own', 'found Alpha');
    end;

    // The Name control of the CardPart 97687 the Card 97688 shows, through the TestPart.
    [Test]
    procedure CardPartOfHost_GetFieldOwnId()
    var
        Pg: TestPage "LT GFI Part Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('own', ReadHost(Pg, 1480767443));
        Pg.Close();
        Expect('own', 'found Alpha');
    end;
}

// al-runner issue 8944: a field a page extension adds with an ApplicationArea of its own, next to one without, on a Card.
page 97746 "LT GFI Area Card"
{
    PageType = Card;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

pageextension 97747 "LT GFI Area Card Ext" extends "LT GFI Area Card"
{
    layout
    {
        addlast(General)
        {
            field(AreaNote; Rec.Note) { ApplicationArea = All; }
            field(PlainExtra; Rec.Extra) { }
        }
    }
}

codeunit 97748 "LT GFI Ext Area Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT GFI Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Name := 'Alpha';
        Row.Note := 'n1';
        Row.Extra := 'x1';
        Row.Insert();
        Commit();
        Clear(Seen);
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryAreaCard(var Pg: TestPage "LT GFI Area Card"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadAreaCard(var Pg: TestPage "LT GFI Area Card"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryAreaCard(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    // The extension's AreaNote states ApplicationArea = All. The ids: the extension's (97747) and the base page's (97746), each with
    // the control's name. GetField finds it by the extension's id; not by the base page's id.
    [Test]
    procedure Card_ExtensionFieldWithArea_ByEitherId()
    var
        Pg: TestPage "LT GFI Area Card";
    begin
        Initialize();
        Pg.OpenView();
        Note('byname', Pg.AreaNote.Value());
        Note('areaext', ReadAreaCard(Pg, 15870752));
        Note('areabase', ReadAreaCard(Pg, 1272101127));
        Pg.Close();
        Expect('byname', 'n1');
        Expect('areaext', 'found n1');
        Expect('areabase', 'error TestFieldNotFound: The field with ID = 1272101127 is not found on the page.');
    end;

    // The extension's PlainExtra on the same page states no ApplicationArea: as at :589, BC 27 finds it by the extension's id,
    // BC 28 and later do not; neither finds it by the base page's id.
    [Test]
    procedure Card_ExtensionFieldWithoutArea_ByEitherId()
    var
        Pg: TestPage "LT GFI Area Card";
    begin
        Initialize();
        Pg.OpenView();
        Note('plainext', ReadAreaCard(Pg, 554948809));
        Note('plainbase', ReadAreaCard(Pg, 1463453138));
        Pg.Close();
#if BC28PLUS
        // BC 28 and later: not found by the extension's id.
        Expect('plainext', 'error TestFieldNotFound: The field with ID = 554948809 is not found on the page.');
#else
        // BC 27: found by the extension's id.
        Expect('plainext', 'found x1');
#endif
        Expect('plainbase', 'error TestFieldNotFound: The field with ID = 1463453138 is not found on the page.');
    end;
}

// The review of aldevtools/BusinessCentral.AL.Runner#8902: ids that a page extension's control has by the extension's id, on a
// Worksheet (an actionref and an action), on the Card that shows a CardPart (a field, read through the part) and on the CardPart
// a RoleCenter shows (a field, read on the RoleCenter itself).
page 97749 "LT GFI Ext Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SheetAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
        area(Promoted)
        {
            actionref(SheetActRef; SheetAct) { }
        }
    }
}

pageextension 97748 "LT GFI Ext Sheet Ext" extends "LT GFI Ext Sheet"
{
    actions
    {
        addlast(Processing)
        {
            action(ExtAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
        addlast(Promoted)
        {
            actionref(ExtActRef; ExtAct) { }
        }
    }
}

pageextension 97739 "LT GFI Part Host Ext" extends "LT GFI Part Host"
{
    layout
    {
        addlast(General)
        {
            field(HostExt; Rec.Note) { ApplicationArea = All; }
        }
    }
}

pageextension 97740 "LT GFI Card Part Ext" extends "LT GFI Card Part"
{
    layout
    {
        addlast(General)
        {
            field(PartExt; Rec.Note) { ApplicationArea = All; }
        }
    }
}

codeunit 97749 "LT GFI Owner Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT GFI Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Name := 'Alpha';
        Row.Note := 'n1';
        Row.Insert();
        Commit();
        Clear(Seen);
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrySheet(var Pg: TestPage "LT GFI Ext Sheet"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadSheet(var Pg: TestPage "LT GFI Ext Sheet"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySheet(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryHostPart(var Pg: TestPage "LT GFI Part Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Part.GetField(Id).Value();
    end;

    local procedure ReadHostPart(var Pg: TestPage "LT GFI Part Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryHostPart(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryRole(var Pg: TestPage "LT GFI Role Center"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadRole(var Pg: TestPage "LT GFI Role Center"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryRole(Pg, Id, Shown) then
            exit('found ' + Shown);
        exit(Failure());
    end;

    // The Worksheet 97749: the extension's actionref and action by the extension's id (97748), the actionref by the base page's
    // id, and the page's own actionref. GetField finds an actionref by its own object's id, as a field whose Value is empty.
    [Test]
    procedure Worksheet_GetFieldExtensionActionIds()
    var
        Pg: TestPage "LT GFI Ext Sheet";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('extref', ReadSheet(Pg, 272406266));
        Note('extact', ReadSheet(Pg, 1258699039));
        Note('extrefbase', ReadSheet(Pg, 1843488919));
        Note('ownref', ReadSheet(Pg, 162346633));
        Pg.Close();
        Expect('extref', 'found ');
        Expect('extact', 'error TestFieldNotFound: The field with ID = 1258699039 is not found on the page.');
        Expect('extrefbase', 'error TestFieldNotFound: The field with ID = 1843488919 is not found on the page.');
        Expect('ownref', 'found ');
    end;

    // The CardPart the Card 97688 shows: GetField on the TestPart with the id of the field the host's extension (97739) adds, by
    // the extension's id and by the host's id.
    [Test]
    procedure CardPartOfHost_GetFieldHostExtensionFieldIds()
    var
        Pg: TestPage "LT GFI Part Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('ext', ReadHostPart(Pg, 712164609));
        Note('base', ReadHostPart(Pg, 125594652));
        Pg.Close();
        Expect('ext', 'error TestFieldNotFound: The field with ID = 712164609 is not found on the page.');
        Expect('base', 'error TestFieldNotFound: The field with ID = 125594652 is not found on the page.');
    end;

    // The RoleCenter 97690: GetField on the page itself with the id of the field the part page's extension (97740) adds, by the
    // extension's id and by the part page's id.
    [Test]
    procedure RoleCenter_GetFieldPartExtensionFieldIds()
    var
        Pg: TestPage "LT GFI Role Center";
    begin
        Initialize();
        Pg.OpenView();
        Note('ext', ReadRole(Pg, 1429087898));
        Note('base', ReadRole(Pg, 2012559612));
        Pg.Close();
        Expect('ext', 'error TestFieldNotFound: The field with ID = 1429087898 is not found on the page.');
        Expect('base', 'error TestFieldNotFound: The field with ID = 2012559612 is not found on the page.');
    end;
}

// The review of aldevtools/BusinessCentral.AL.Runner#8934: the cuegroups of the CardPart 97680 read through the Card 97735 by
// their ids, through the TestPart; and the DateFormula and wide Boolean fields of page 97736 holding a blank formula and false.
codeunit 97750 "LT GFI Cue Review Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT GFI Cue Row";
        Extra: Record "LT GFI Cue Extra Row";
    begin
        Row.DeleteAll();
        Extra.DeleteAll();
        Extra."No." := 'R1';
        Extra.FlagValue := false;
        Extra.Insert();
        Row."No." := 'R1';
        Row.TextWord := 'Alpha';
        Row.TextNumber := '42';
        Row.CodeWord := 'R1';
        Row.CodeNumber := '7';
        Row.IntValue := 5;
        Row.IntZero := 0;
        Row.DecValue := 1.5;
        Row.DecBig := 1234.5;
        Row.BoolValue := true;
        Row.DayValue := DMY2Date(3, 3, 2026);
        Row.BigValue := 77;
        Row.OptValue := Row.OptValue::Beta;
        Row.AtValue := 103000T;
        Row.StampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        Row.GuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        Row.KindValue := Row.KindValue::Beta;
        Row.SpanValue := 90000;
        Row.Insert();
        Commit();
        Clear(Seen);
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryHostPart(var Host: TestPage "LT GFI Cue Part Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Host.CuePart.GetField(Id).Value();
    end;

    local procedure ReadHostPart(var Host: TestPage "LT GFI Cue Part Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryHostPart(Host, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    [TryFunction]
    local procedure TryExtra(var Pg: TestPage "LT GFI Cue Extra"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadExtra(var Pg: TestPage "LT GFI Cue Extra"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryExtra(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // The cuegroups of the CardPart 97680 read through the Card 97735: each field's Value through the TestPart's GetField with
    // the id of the control on page 97680.
    [Test]
    procedure CueTypesPartThroughHost_ValueById()
    var
        Host: TestPage "LT GFI Cue Part Host";
    begin
        Initialize();
        Host.OpenView();
        Note('CueTextWord', ReadHostPart(Host, 26977565));
        Note('CueTextNumber', ReadHostPart(Host, 1688402688));
        Note('CueCodeWord', ReadHostPart(Host, 1587224453));
        Note('CueCodeNumber', ReadHostPart(Host, 717132888));
        Note('CueIntValue', ReadHostPart(Host, 1897462670));
        Note('CueIntZero', ReadHostPart(Host, 258298535));
        Note('CueDecValue', ReadHostPart(Host, 1218698967));
        Note('CueDecBig', ReadHostPart(Host, 737049792));
        Note('CueBoolValue', ReadHostPart(Host, 1213531979));
        Note('CueDayValue', ReadHostPart(Host, 865399911));
        Note('CueBigValue', ReadHostPart(Host, 1009768583));
        Note('CueOptValue', ReadHostPart(Host, 1863129850));
        Note('CueAtValue', ReadHostPart(Host, 62956608));
        Note('CueStampValue', ReadHostPart(Host, 1525930642));
        Note('CueGuidValue', ReadHostPart(Host, 1580321858));
        Note('CueKindValue', ReadHostPart(Host, 1381938349));
        Note('CueSpanValue', ReadHostPart(Host, 1624429455));
        Note('WideCodeWord', ReadHostPart(Host, 275062239));
        Note('WideIntValue', ReadHostPart(Host, 2143231722));
        Host.Close();
        Expect('CueTextWord', '0');
        Expect('CueTextNumber', '0');
        Expect('CueCodeWord', '0');
        Expect('CueCodeNumber', '0');
        Expect('CueIntValue', '5');
        Expect('CueIntZero', '0');
        Expect('CueDecValue', '1.50');
        Expect('CueDecBig', '1,234.50');
        Expect('CueBoolValue', '0');
        Expect('CueDayValue', '0');
        Expect('CueBigValue', '0');
        Expect('CueOptValue', '1');
        Expect('CueAtValue', '0');
        Expect('CueStampValue', '0');
        Expect('CueGuidValue', '0');
        Expect('CueKindValue', '1');
        Expect('CueSpanValue', '0');
        Expect('WideCodeWord', '0');
        Expect('WideIntValue', '5');
    end;

    // The DateFormula field holding a blank formula and the Boolean field in the wide cuegroup holding false, on a Card: by
    // name, then through GetField by id.
    [Test]
    procedure CueBlankDateFormulaAndWideFalse_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Extra";
    begin
        Initialize();
        Pg.OpenView();
        Note('FormulaValue', Pg.CueFormulaValue.Value() + '|' + ReadExtra(Pg, 1631619223));
        Note('WideFlagValue', Pg.WideFlagValue.Value() + '|' + ReadExtra(Pg, 1182527305));
        Pg.Close();
        Expect('FormulaValue', '0|0');
        Expect('WideFlagValue', '0|0');
    end;
}

// The calls of Card_ReadsThroughGetField and the containers of CueCard_OtherContainers on the other page kinds that show fields by
// their id: a List (97786), a Document (97787), a CardPart (97789) and a ListPart (97794) opened as a TestPage of their own, and
// the ListPart read through the TestPart of a Card (97795) and of the Document.
page 97786 "LT GFI Kind List"
{
    PageType = List;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(KRowNo; Rec."No.") { }
            }
            group(General)
            {
                field(KName; Rec.Name) { }
                field(KPrice; Rec."Unit Price") { }
                field(KVar; VarText)
                {
                    Caption = 'Var Text';
                }
                label(KLabel)
                {
                    Caption = 'Info';
                }
                field(KHidden; Rec.Name)
                {
                    Visible = false;
                }
                group(Inner)
                {
                    field(KInner; Rec.Name) { }
                }
            }
            cuegroup(KCues)
            {
                field(KCueName; Rec.Name) { }
            }
            fixed(KFixed)
            {
                group(KFixedGroup)
                {
                    field(KFixedName; Rec.Name) { }
                }
            }
            grid(KGrid)
            {
                field(KGridName; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(KAct) { }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarText := 'G-' + Rec."No.";
    end;

    var
        VarText: Text[30];
}

page 97787 "LT GFI Kind Doc"
{
    PageType = Document;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(KName; Rec.Name) { }
                field(KPrice; Rec."Unit Price") { }
                field(KVar; VarText)
                {
                    Caption = 'Var Text';
                }
                label(KLabel)
                {
                    Caption = 'Info';
                }
                field(KHidden; Rec.Name)
                {
                    Visible = false;
                }
                group(Inner)
                {
                    field(KInner; Rec.Name) { }
                }
            }
            cuegroup(KCues)
            {
                field(KCueName; Rec.Name) { }
            }
            fixed(KFixed)
            {
                group(KFixedGroup)
                {
                    field(KFixedName; Rec.Name) { }
                }
            }
            grid(KGrid)
            {
                field(KGridName; Rec.Name) { }
            }
            part(Lines; "LT GFI Kind List Part") { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(KAct) { }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarText := 'G-' + Rec."No.";
    end;

    var
        VarText: Text[30];
}

page 97789 "LT GFI Kind Card Part"
{
    PageType = CardPart;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(KName; Rec.Name) { }
                field(KPrice; Rec."Unit Price") { }
                field(KVar; VarText)
                {
                    Caption = 'Var Text';
                }
                label(KLabel)
                {
                    Caption = 'Info';
                }
                field(KHidden; Rec.Name)
                {
                    Visible = false;
                }
                group(Inner)
                {
                    field(KInner; Rec.Name) { }
                }
            }
            cuegroup(KCues)
            {
                field(KCueName; Rec.Name) { }
            }
            fixed(KFixed)
            {
                group(KFixedGroup)
                {
                    field(KFixedName; Rec.Name) { }
                }
            }
            grid(KGrid)
            {
                field(KGridName; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(KAct) { }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarText := 'G-' + Rec."No.";
    end;

    var
        VarText: Text[30];
}

page 97794 "LT GFI Kind List Part"
{
    PageType = ListPart;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(KRowNo; Rec."No.") { }
            }
            group(General)
            {
                field(KName; Rec.Name) { }
                field(KPrice; Rec."Unit Price") { }
                field(KVar; VarText)
                {
                    Caption = 'Var Text';
                }
                label(KLabel)
                {
                    Caption = 'Info';
                }
                field(KHidden; Rec.Name)
                {
                    Visible = false;
                }
                group(Inner)
                {
                    field(KInner; Rec.Name) { }
                }
            }
            cuegroup(KCues)
            {
                field(KCueName; Rec.Name) { }
            }
            fixed(KFixed)
            {
                group(KFixedGroup)
                {
                    field(KFixedName; Rec.Name) { }
                }
            }
            grid(KGrid)
            {
                field(KGridName; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(KAct) { }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarText := 'G-' + Rec."No.";
    end;

    var
        VarText: Text[30];
}

page 97795 "LT GFI Kind Host"
{
    PageType = Card;
    SourceTable = "LT GFI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT GFI Kind List Part") { }
        }
    }
}

pageextension 97786 "LT GFI Kind List Ext" extends "LT GFI Kind List"
{
    layout
    {
        addlast(General)
        {
            field(KExt; Rec.Name) { }
        }
    }
}

pageextension 97787 "LT GFI Kind Doc Ext" extends "LT GFI Kind Doc"
{
    layout
    {
        addlast(General)
        {
            field(KExt; Rec.Name) { }
        }
    }
}

pageextension 97789 "LT GFI Kind Card Part Ext" extends "LT GFI Kind Card Part"
{
    layout
    {
        addlast(General)
        {
            field(KExt; Rec.Name) { }
        }
    }
}

pageextension 97794 "LT GFI Kind List Part Ext" extends "LT GFI Kind List Part"
{
    layout
    {
        addlast(General)
        {
            field(KExt; Rec.Name) { }
        }
    }
}

// A field control in a cuegroup that shows no Normal field of the source table: a page variable of each type, an expression, a label, a
// FlowField, and an Integer and an Enum of up to four and more digits; on a Card (97796), a CardPart (97784), a List (97797), a
// Document (97798) and a ListPart (97799) opened as a TestPage of their own, and on the CardPart a Card (97783) shows.
enum 97803 "LT GFI Cue Big Kind"
{
    Extensible = false;

    value(0; None) { }
    value(12; Dozen) { }
    value(999; Top) { }
    value(1000; Big) { }
}

table 97803 "LT GFI Cue Source Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; BigKind; Enum "LT GFI Cue Big Kind") { }
        field(3; FlowText; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT GFI Row".Name where("No." = field("No.")));
        }
        field(4; FlowFlag; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT GFI Row" where("No." = field("No.")));
        }
        field(5; FlowCount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT GFI Row");
        }
        field(6; DozenKind; Enum "LT GFI Cue Big Kind") { }
        field(7; TopKind; Enum "LT GFI Cue Big Kind") { }
        field(8; Int12; Integer) { }
        field(9; Int999; Integer) { }
        field(10; Int1000; Integer) { }
        field(11; IntMillion; Integer) { }
        field(12; IntMinus5; Integer) { }
        field(13; IntMinus999; Integer) { }
        field(15; IntMinus99; Integer) { }
        field(16; IntMinus100; Integer) { }
        field(14; IntMinus1000; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 97796 "LT GFI Cue Source"
{
    PageType = Card;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(VarText; VarTextValue) { }
                field(VarCode; VarCodeValue) { }
                field(VarInt; VarIntValue) { }
                field(VarDec; VarDecValue) { }
                field(VarBool; VarBoolValue) { }
                field(VarDay; VarDayValue) { }
                field(VarBig; VarBigValue) { }
                field(VarOpt; VarOptValue) { }
                field(VarAt; VarAtValue) { }
                field(VarStamp; VarStampValue) { }
                field(VarGuid; VarGuidValue) { }
                field(VarKind; VarKindValue) { }
                field(VarSpan; VarSpanValue) { }
                field(ExprText; 'x' + Rec."No.") { }
                label(LabelText)
                {
                    Caption = 'Info';
                }
                field(FlowText; Rec.FlowText) { }
                field(FlowFlag; Rec.FlowFlag) { }
                field(FlowCount; Rec.FlowCount) { }
                field(DozenKind; Rec.DozenKind) { }
                field(TopKind; Rec.TopKind) { }
                field(BigKind; Rec.BigKind) { }
                field(Int12; Rec.Int12) { }
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMillion; Rec.IntMillion) { }
                field(IntMinus5; Rec.IntMinus5) { }
                field(IntMinus99; Rec.IntMinus99) { }
                field(IntMinus100; Rec.IntMinus100) { }
                field(IntMinus999; Rec.IntMinus999) { }
                field(IntMinus1000; Rec.IntMinus1000) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideVarText; VarTextValue) { }
                field(WideVarCode; VarCodeValue) { }
                field(WideVarInt; VarIntValue) { }
                field(WideVarDec; VarDecValue) { }
                field(WideVarBool; VarBoolValue) { }
                field(WideFlowText; Rec.FlowText) { }
                field(WideInt999; Rec.Int999) { }
                field(WideInt1000; Rec.Int1000) { }
                field(WideIntMinus1000; Rec.IntMinus1000) { }
                label(WideLabel)
                {
                    Caption = 'Info';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarTextValue := 'Alpha';
        VarCodeValue := 'R1';
        VarIntValue := 5;
        VarDecValue := 1.5;
        VarBoolValue := true;
        VarDayValue := DMY2Date(3, 3, 2026);
        VarBigValue := 77;
        VarOptValue := 1;
        VarAtValue := 103000T;
        VarStampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        VarGuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        VarKindValue := "LT GFI Cue Kind"::Beta;
        VarSpanValue := 90000;
    end;

    var
        VarTextValue: Text[30];
        VarCodeValue: Code[10];
        VarIntValue: Integer;
        VarDecValue: Decimal;
        VarBoolValue: Boolean;
        VarDayValue: Date;
        VarBigValue: BigInteger;
        VarOptValue: Option Alpha,Beta;
        VarAtValue: Time;
        VarStampValue: DateTime;
        VarGuidValue: Guid;
        VarKindValue: Enum "LT GFI Cue Kind";
        VarSpanValue: Duration;
}

page 97784 "LT GFI Cue Source Part"
{
    PageType = CardPart;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(VarText; VarTextValue) { }
                field(VarCode; VarCodeValue) { }
                field(VarInt; VarIntValue) { }
                field(VarDec; VarDecValue) { }
                field(VarBool; VarBoolValue) { }
                field(VarDay; VarDayValue) { }
                field(VarBig; VarBigValue) { }
                field(VarOpt; VarOptValue) { }
                field(VarAt; VarAtValue) { }
                field(VarStamp; VarStampValue) { }
                field(VarGuid; VarGuidValue) { }
                field(VarKind; VarKindValue) { }
                field(VarSpan; VarSpanValue) { }
                field(ExprText; 'x' + Rec."No.") { }
                label(LabelText)
                {
                    Caption = 'Info';
                }
                field(FlowText; Rec.FlowText) { }
                field(FlowFlag; Rec.FlowFlag) { }
                field(FlowCount; Rec.FlowCount) { }
                field(DozenKind; Rec.DozenKind) { }
                field(TopKind; Rec.TopKind) { }
                field(BigKind; Rec.BigKind) { }
                field(Int12; Rec.Int12) { }
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMillion; Rec.IntMillion) { }
                field(IntMinus5; Rec.IntMinus5) { }
                field(IntMinus99; Rec.IntMinus99) { }
                field(IntMinus100; Rec.IntMinus100) { }
                field(IntMinus999; Rec.IntMinus999) { }
                field(IntMinus1000; Rec.IntMinus1000) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideVarText; VarTextValue) { }
                field(WideVarCode; VarCodeValue) { }
                field(WideVarInt; VarIntValue) { }
                field(WideVarDec; VarDecValue) { }
                field(WideVarBool; VarBoolValue) { }
                field(WideFlowText; Rec.FlowText) { }
                field(WideInt999; Rec.Int999) { }
                field(WideInt1000; Rec.Int1000) { }
                field(WideIntMinus1000; Rec.IntMinus1000) { }
                label(WideLabel)
                {
                    Caption = 'Info';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarTextValue := 'Alpha';
        VarCodeValue := 'R1';
        VarIntValue := 5;
        VarDecValue := 1.5;
        VarBoolValue := true;
        VarDayValue := DMY2Date(3, 3, 2026);
        VarBigValue := 77;
        VarOptValue := 1;
        VarAtValue := 103000T;
        VarStampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        VarGuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        VarKindValue := "LT GFI Cue Kind"::Beta;
        VarSpanValue := 90000;
    end;

    var
        VarTextValue: Text[30];
        VarCodeValue: Code[10];
        VarIntValue: Integer;
        VarDecValue: Decimal;
        VarBoolValue: Boolean;
        VarDayValue: Date;
        VarBigValue: BigInteger;
        VarOptValue: Option Alpha,Beta;
        VarAtValue: Time;
        VarStampValue: DateTime;
        VarGuidValue: Guid;
        VarKindValue: Enum "LT GFI Cue Kind";
        VarSpanValue: Duration;
}

page 97797 "LT GFI Cue Source List"
{
    PageType = List;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."No.") { }
            }
            cuegroup(Cues)
            {
                field(VarText; VarTextValue) { }
                field(VarCode; VarCodeValue) { }
                field(VarInt; VarIntValue) { }
                field(VarDec; VarDecValue) { }
                field(VarBool; VarBoolValue) { }
                field(VarDay; VarDayValue) { }
                field(VarBig; VarBigValue) { }
                field(VarOpt; VarOptValue) { }
                field(VarAt; VarAtValue) { }
                field(VarStamp; VarStampValue) { }
                field(VarGuid; VarGuidValue) { }
                field(VarKind; VarKindValue) { }
                field(VarSpan; VarSpanValue) { }
                field(ExprText; 'x' + Rec."No.") { }
                label(LabelText)
                {
                    Caption = 'Info';
                }
                field(FlowText; Rec.FlowText) { }
                field(FlowFlag; Rec.FlowFlag) { }
                field(FlowCount; Rec.FlowCount) { }
                field(DozenKind; Rec.DozenKind) { }
                field(TopKind; Rec.TopKind) { }
                field(BigKind; Rec.BigKind) { }
                field(Int12; Rec.Int12) { }
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMillion; Rec.IntMillion) { }
                field(IntMinus5; Rec.IntMinus5) { }
                field(IntMinus99; Rec.IntMinus99) { }
                field(IntMinus100; Rec.IntMinus100) { }
                field(IntMinus999; Rec.IntMinus999) { }
                field(IntMinus1000; Rec.IntMinus1000) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideVarText; VarTextValue) { }
                field(WideVarCode; VarCodeValue) { }
                field(WideVarInt; VarIntValue) { }
                field(WideVarDec; VarDecValue) { }
                field(WideVarBool; VarBoolValue) { }
                field(WideFlowText; Rec.FlowText) { }
                field(WideInt999; Rec.Int999) { }
                field(WideInt1000; Rec.Int1000) { }
                field(WideIntMinus1000; Rec.IntMinus1000) { }
                label(WideLabel)
                {
                    Caption = 'Info';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarTextValue := 'Alpha';
        VarCodeValue := 'R1';
        VarIntValue := 5;
        VarDecValue := 1.5;
        VarBoolValue := true;
        VarDayValue := DMY2Date(3, 3, 2026);
        VarBigValue := 77;
        VarOptValue := 1;
        VarAtValue := 103000T;
        VarStampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        VarGuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        VarKindValue := "LT GFI Cue Kind"::Beta;
        VarSpanValue := 90000;
    end;

    var
        VarTextValue: Text[30];
        VarCodeValue: Code[10];
        VarIntValue: Integer;
        VarDecValue: Decimal;
        VarBoolValue: Boolean;
        VarDayValue: Date;
        VarBigValue: BigInteger;
        VarOptValue: Option Alpha,Beta;
        VarAtValue: Time;
        VarStampValue: DateTime;
        VarGuidValue: Guid;
        VarKindValue: Enum "LT GFI Cue Kind";
        VarSpanValue: Duration;
}

page 97798 "LT GFI Cue Source Doc"
{
    PageType = Document;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(VarText; VarTextValue) { }
                field(VarCode; VarCodeValue) { }
                field(VarInt; VarIntValue) { }
                field(VarDec; VarDecValue) { }
                field(VarBool; VarBoolValue) { }
                field(VarDay; VarDayValue) { }
                field(VarBig; VarBigValue) { }
                field(VarOpt; VarOptValue) { }
                field(VarAt; VarAtValue) { }
                field(VarStamp; VarStampValue) { }
                field(VarGuid; VarGuidValue) { }
                field(VarKind; VarKindValue) { }
                field(VarSpan; VarSpanValue) { }
                field(ExprText; 'x' + Rec."No.") { }
                label(LabelText)
                {
                    Caption = 'Info';
                }
                field(FlowText; Rec.FlowText) { }
                field(FlowFlag; Rec.FlowFlag) { }
                field(FlowCount; Rec.FlowCount) { }
                field(DozenKind; Rec.DozenKind) { }
                field(TopKind; Rec.TopKind) { }
                field(BigKind; Rec.BigKind) { }
                field(Int12; Rec.Int12) { }
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMillion; Rec.IntMillion) { }
                field(IntMinus5; Rec.IntMinus5) { }
                field(IntMinus99; Rec.IntMinus99) { }
                field(IntMinus100; Rec.IntMinus100) { }
                field(IntMinus999; Rec.IntMinus999) { }
                field(IntMinus1000; Rec.IntMinus1000) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideVarText; VarTextValue) { }
                field(WideVarCode; VarCodeValue) { }
                field(WideVarInt; VarIntValue) { }
                field(WideVarDec; VarDecValue) { }
                field(WideVarBool; VarBoolValue) { }
                field(WideFlowText; Rec.FlowText) { }
                field(WideInt999; Rec.Int999) { }
                field(WideInt1000; Rec.Int1000) { }
                field(WideIntMinus1000; Rec.IntMinus1000) { }
                label(WideLabel)
                {
                    Caption = 'Info';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarTextValue := 'Alpha';
        VarCodeValue := 'R1';
        VarIntValue := 5;
        VarDecValue := 1.5;
        VarBoolValue := true;
        VarDayValue := DMY2Date(3, 3, 2026);
        VarBigValue := 77;
        VarOptValue := 1;
        VarAtValue := 103000T;
        VarStampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        VarGuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        VarKindValue := "LT GFI Cue Kind"::Beta;
        VarSpanValue := 90000;
    end;

    var
        VarTextValue: Text[30];
        VarCodeValue: Code[10];
        VarIntValue: Integer;
        VarDecValue: Decimal;
        VarBoolValue: Boolean;
        VarDayValue: Date;
        VarBigValue: BigInteger;
        VarOptValue: Option Alpha,Beta;
        VarAtValue: Time;
        VarStampValue: DateTime;
        VarGuidValue: Guid;
        VarKindValue: Enum "LT GFI Cue Kind";
        VarSpanValue: Duration;
}

page 97799 "LT GFI Cue Source Lines"
{
    PageType = ListPart;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."No.") { }
            }
            cuegroup(Cues)
            {
                field(VarText; VarTextValue) { }
                field(VarCode; VarCodeValue) { }
                field(VarInt; VarIntValue) { }
                field(VarDec; VarDecValue) { }
                field(VarBool; VarBoolValue) { }
                field(VarDay; VarDayValue) { }
                field(VarBig; VarBigValue) { }
                field(VarOpt; VarOptValue) { }
                field(VarAt; VarAtValue) { }
                field(VarStamp; VarStampValue) { }
                field(VarGuid; VarGuidValue) { }
                field(VarKind; VarKindValue) { }
                field(VarSpan; VarSpanValue) { }
                field(ExprText; 'x' + Rec."No.") { }
                label(LabelText)
                {
                    Caption = 'Info';
                }
                field(FlowText; Rec.FlowText) { }
                field(FlowFlag; Rec.FlowFlag) { }
                field(FlowCount; Rec.FlowCount) { }
                field(DozenKind; Rec.DozenKind) { }
                field(TopKind; Rec.TopKind) { }
                field(BigKind; Rec.BigKind) { }
                field(Int12; Rec.Int12) { }
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMillion; Rec.IntMillion) { }
                field(IntMinus5; Rec.IntMinus5) { }
                field(IntMinus99; Rec.IntMinus99) { }
                field(IntMinus100; Rec.IntMinus100) { }
                field(IntMinus999; Rec.IntMinus999) { }
                field(IntMinus1000; Rec.IntMinus1000) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideVarText; VarTextValue) { }
                field(WideVarCode; VarCodeValue) { }
                field(WideVarInt; VarIntValue) { }
                field(WideVarDec; VarDecValue) { }
                field(WideVarBool; VarBoolValue) { }
                field(WideFlowText; Rec.FlowText) { }
                field(WideInt999; Rec.Int999) { }
                field(WideInt1000; Rec.Int1000) { }
                field(WideIntMinus1000; Rec.IntMinus1000) { }
                label(WideLabel)
                {
                    Caption = 'Info';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarTextValue := 'Alpha';
        VarCodeValue := 'R1';
        VarIntValue := 5;
        VarDecValue := 1.5;
        VarBoolValue := true;
        VarDayValue := DMY2Date(3, 3, 2026);
        VarBigValue := 77;
        VarOptValue := 1;
        VarAtValue := 103000T;
        VarStampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        VarGuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        VarKindValue := "LT GFI Cue Kind"::Beta;
        VarSpanValue := 90000;
    end;

    var
        VarTextValue: Text[30];
        VarCodeValue: Code[10];
        VarIntValue: Integer;
        VarDecValue: Decimal;
        VarBoolValue: Boolean;
        VarDayValue: Date;
        VarBigValue: BigInteger;
        VarOptValue: Option Alpha,Beta;
        VarAtValue: Time;
        VarStampValue: DateTime;
        VarGuidValue: Guid;
        VarKindValue: Enum "LT GFI Cue Kind";
        VarSpanValue: Duration;
}

page 97782 "LT GFI Cue Source Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(VarText; VarTextValue) { }
                field(VarCode; VarCodeValue) { }
                field(VarInt; VarIntValue) { }
                field(VarDec; VarDecValue) { }
                field(VarBool; VarBoolValue) { }
                field(VarDay; VarDayValue) { }
                field(VarBig; VarBigValue) { }
                field(VarOpt; VarOptValue) { }
                field(VarAt; VarAtValue) { }
                field(VarStamp; VarStampValue) { }
                field(VarGuid; VarGuidValue) { }
                field(VarKind; VarKindValue) { }
                field(VarSpan; VarSpanValue) { }
                field(ExprText; 'x' + Rec."No.") { }
                label(LabelText)
                {
                    Caption = 'Info';
                }
                field(FlowText; Rec.FlowText) { }
                field(FlowFlag; Rec.FlowFlag) { }
                field(FlowCount; Rec.FlowCount) { }
                field(DozenKind; Rec.DozenKind) { }
                field(TopKind; Rec.TopKind) { }
                field(BigKind; Rec.BigKind) { }
                field(Int12; Rec.Int12) { }
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMillion; Rec.IntMillion) { }
                field(IntMinus5; Rec.IntMinus5) { }
                field(IntMinus99; Rec.IntMinus99) { }
                field(IntMinus100; Rec.IntMinus100) { }
                field(IntMinus999; Rec.IntMinus999) { }
                field(IntMinus1000; Rec.IntMinus1000) { }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideVarText; VarTextValue) { }
                field(WideVarCode; VarCodeValue) { }
                field(WideVarInt; VarIntValue) { }
                field(WideVarDec; VarDecValue) { }
                field(WideVarBool; VarBoolValue) { }
                field(WideFlowText; Rec.FlowText) { }
                field(WideInt999; Rec.Int999) { }
                field(WideInt1000; Rec.Int1000) { }
                field(WideIntMinus1000; Rec.IntMinus1000) { }
                label(WideLabel)
                {
                    Caption = 'Info';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarTextValue := 'Alpha';
        VarCodeValue := 'R1';
        VarIntValue := 5;
        VarDecValue := 1.5;
        VarBoolValue := true;
        VarDayValue := DMY2Date(3, 3, 2026);
        VarBigValue := 77;
        VarOptValue := 1;
        VarAtValue := 103000T;
        VarStampValue := CreateDateTime(DMY2Date(3, 3, 2026), 103000T);
        VarGuidValue := '{0F2E7C52-6E0B-4F51-9C3A-1B2C3D4E5F60}';
        VarKindValue := "LT GFI Cue Kind"::Beta;
        VarSpanValue := 90000;
    end;

    var
        VarTextValue: Text[30];
        VarCodeValue: Code[10];
        VarIntValue: Integer;
        VarDecValue: Decimal;
        VarBoolValue: Boolean;
        VarDayValue: Date;
        VarBigValue: BigInteger;
        VarOptValue: Option Alpha,Beta;
        VarAtValue: Time;
        VarStampValue: DateTime;
        VarGuidValue: Guid;
        VarKindValue: Enum "LT GFI Cue Kind";
        VarSpanValue: Duration;
}

page 97783 "LT GFI Cue Source Host"
{
    PageType = Card;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT GFI Cue Source Part") { }
            part(Rows; "LT GFI Cue Source Lines") { }
        }
    }
}

// An Integer in a cuegroup in other places: on a ListPlus (97770), a NavigatePage (97771), a StandardDialog (97772), a ConfirmationDialog
// (97773) and a page without PageType (97774), and in the CardPart and the ListPart of a Document (97775), a List (97776), a ListPlus
// (97777), a Worksheet (97778) and a NavigatePage (97779). Left out: a RoleCenter, whose parts show no row to a TestPage that only opens it.
page 97770 "LT GFI On ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMinus100; Rec.IntMinus100) { }
            }
        }
    }
}

page 97771 "LT GFI On NavigatePage"
{
    PageType = NavigatePage;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMinus100; Rec.IntMinus100) { }
            }
        }
    }
}

page 97772 "LT GFI On StandardDialog"
{
    PageType = StandardDialog;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMinus100; Rec.IntMinus100) { }
            }
        }
    }
}

page 97773 "LT GFI On ConfirmationDialog"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMinus100; Rec.IntMinus100) { }
            }
        }
    }
}

page 97774 "LT GFI On NoPageType"
{
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(Int999; Rec.Int999) { }
                field(Int1000; Rec.Int1000) { }
                field(IntMinus100; Rec.IntMinus100) { }
            }
        }
    }
}

page 97775 "LT GFI In Document"
{
    PageType = Document;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(CardLines; "LT GFI Cue Source Part") { }
            part(ListLines; "LT GFI Cue Source Lines") { }
        }
    }
}

page 97776 "LT GFI In List"
{
    PageType = List;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(RowNo; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(CardLines; "LT GFI Cue Source Part") { }
            part(ListLines; "LT GFI Cue Source Lines") { }
        }
    }
}

page 97777 "LT GFI In ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(CardLines; "LT GFI Cue Source Part") { }
            part(ListLines; "LT GFI Cue Source Lines") { }
        }
    }
}

page 97778 "LT GFI In Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(CardLines; "LT GFI Cue Source Part") { }
            part(ListLines; "LT GFI Cue Source Lines") { }
        }
    }
}

page 97779 "LT GFI In NavigatePage"
{
    PageType = NavigatePage;
    SourceTable = "LT GFI Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(CardLines; "LT GFI Cue Source Part") { }
            part(ListLines; "LT GFI Cue Source Lines") { }
        }
    }
}

// A Text, an Enum and an Integer field a page extension adds to the cuegroup of the Card.
pageextension 97796 "LT GFI Cue Source Ext" extends "LT GFI Cue Source"
{
    layout
    {
        addlast(Cues)
        {
            field(ExtCode; Rec."No.") { ApplicationArea = All; }
            field(ExtKind; Rec.BigKind) { ApplicationArea = All; }
            field(ExtCount; Rec.FlowCount) { ApplicationArea = All; }
        }
    }
}

codeunit 97809 "LT GFI Other Kinds Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Dictionary of [Text, Text];

    local procedure Initialize()
    var
        Row: Record "LT GFI Row";
        Source: Record "LT GFI Cue Source Row";
    begin
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Name := 'Alpha';
        Row."Unit Price" := 1.5;
        Row.Insert();
        Source.DeleteAll();
        Source."No." := 'R1';
        Source.BigKind := Source.BigKind::Big;
        Source.DozenKind := Source.DozenKind::Dozen;
        Source.TopKind := Source.TopKind::Top;
        Source.Int12 := 12;
        Source.Int999 := 999;
        Source.Int1000 := 1000;
        Source.IntMillion := 1234567;
        Source.IntMinus5 := -5;
        Source.IntMinus99 := -99;
        Source.IntMinus100 := -100;
        Source.IntMinus999 := -999;
        Source.IntMinus1000 := -1000;
        Source.Insert();
        Commit();
        Clear(Seen);
    end;

    local procedure Note(What: Text; Actual: Text)
    begin
        Seen.Set(What, Actual);
    end;

    local procedure Expect(What: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Seen.Get(What), What);
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryList(var Pg: TestPage "LT GFI Kind List"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadList(var Pg: TestPage "LT GFI Kind List"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryList(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Every read-only call on the Decimal control, the label and the control bound to a page variable, by the id and by the name.
    [Test]
    procedure List_ReadsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('byid', Format(Pg.GetField(1397747292).Visible()) + '/' + Format(Pg.GetField(1397747292).Enabled()) + '/' + Format(Pg.GetField(1397747292).Editable()) + '/' +
          Format(Pg.GetField(1397747292).AsDecimal()) + '/' + Format(Pg.GetField(1397747292).HideValue()) + '/' + Format(Pg.GetField(1397747292).ShowMandatory()) + '/' +
          Format(Pg.GetField(1397747292).ValidationErrorCount()) + '/' + Pg.GetField(1397747292).Caption() + '/' + Pg.GetField(1397747292).Value() + '/' +
          Pg.GetField(1451208020).Caption() + '/' + Pg.GetField(1451208020).Value() + '/' + Format(Pg.GetField(1451208020).Editable()) + '/' +
          Pg.GetField(1299802103).Value() + '/' + Format(Pg.GetField(1299802103).Visible()));
        Note('direct', Format(Pg.KPrice.Visible()) + '/' + Format(Pg.KPrice.Enabled()) + '/' + Format(Pg.KPrice.Editable()) + '/' +
          Format(Pg.KPrice.AsDecimal()) + '/' + Format(Pg.KPrice.HideValue()) + '/' + Format(Pg.KPrice.ShowMandatory()) + '/' +
          Format(Pg.KPrice.ValidationErrorCount()) + '/' + Pg.KPrice.Caption() + '/' + Pg.KPrice.Value() + '/' +
          Pg.KVar.Caption() + '/' + Pg.KVar.Value() + '/' + Format(Pg.KVar.Editable()) + '/' +
          Pg.KLabel.Value() + '/' + Format(Pg.KLabel.Visible()));
        Pg.GetField(1397747292).AssertEquals(1.5);
        Pg.Close();
        Expect('byid', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
        Expect('direct', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
    end;

    // SetValue through GetField: the control by its name shows the value, and Close saves it.
    [Test]
    procedure List_SetValueThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GetField(1577712242).SetValue('Zed');
        Note('shown', Pg.KName.Value() + '/' + Pg.GetField(1949032697).Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('shown', 'Zed/Zed');
        Expect('stored', 'Zed');
    end;

    // Fields in the containers, then the ids of the containers, a hidden field, groups, the repeater.
    [Test]
    procedure List_ContainersThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List";
    begin
        Initialize();
        Pg.OpenView();
        Note('infixed', ReadList(Pg, 712528160));
        Note('ingrid', ReadList(Pg, 1625831114));
        Note('incues', ReadList(Pg, 935666581));
        Note('ininner', ReadList(Pg, 1949032697));
        Note('cues', ReadList(Pg, 331458217));
        Note('fixed', ReadList(Pg, 478238009));
        Note('grid', ReadList(Pg, 1334360017));
        Note('hidden', ReadList(Pg, 1147212005));
        Note('group', ReadList(Pg, 2047627828));
        Note('inner', ReadList(Pg, 343955212));
        Note('repeater', ReadList(Pg, 814239389));
        Pg.Close();
        Expect('infixed', 'Alpha');
        Expect('ingrid', 'Alpha');
        Expect('incues', '0');
        Expect('ininner', 'Alpha');
        Expect('cues', '');
        Expect('fixed', '');
        Expect('grid', '');
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 1147212005 is not found on the page.');
        Expect('group', 'error TestFieldNotFound: The field with ID = 2047627828 is not found on the page.');
        Expect('inner', 'error TestFieldNotFound: The field with ID = 343955212 is not found on the page.');
        Expect('repeater', 'error TestFieldNotFound: The field with ID = 814239389 is not found on the page.');
    end;

    // Ids that find nothing: no control, an area, an action, an extension field by the id of the page, and a control of the host or of a part.
    [Test]
    procedure List_OtherIdsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List";
    begin
        Initialize();
        Pg.OpenView();
        Note('missing', ReadList(Pg, 690987317));
        Note('content', ReadList(Pg, 999227597));
        Note('action', ReadList(Pg, 1159009967));
        Note('extbase', ReadList(Pg, 875082432));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 690987317 is not found on the page.');
        Expect('content', 'error TestFieldNotFound: The field with ID = 999227597 is not found on the page.');
        Expect('action', 'error TestFieldNotFound: The field with ID = 1159009967 is not found on the page.');
        Expect('extbase', 'error TestFieldNotFound: The field with ID = 875082432 is not found on the page.');
    end;

    // A field a page extension adds without an ApplicationArea, by the extension's id: BC 27 finds it, BC 28 does not.
    [Test]
    procedure List_ExtensionFieldThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List";
    begin
        Initialize();
        Pg.OpenView();
        Note('ext', ReadList(Pg, 875082432));
        Pg.Close();
#if BC28PLUS
        Expect('ext', 'error TestFieldNotFound: The field with ID = 875082432 is not found on the page.');
#else
        Expect('ext', 'Alpha');
#endif
    end;

    [TryFunction]
    local procedure TryDocument(var Pg: TestPage "LT GFI Kind Doc"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadDocument(var Pg: TestPage "LT GFI Kind Doc"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryDocument(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Every read-only call on the Decimal control, the label and the control bound to a page variable, by the id and by the name.
    [Test]
    procedure Document_ReadsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('byid', Format(Pg.GetField(458998437).Visible()) + '/' + Format(Pg.GetField(458998437).Enabled()) + '/' + Format(Pg.GetField(458998437).Editable()) + '/' +
          Format(Pg.GetField(458998437).AsDecimal()) + '/' + Format(Pg.GetField(458998437).HideValue()) + '/' + Format(Pg.GetField(458998437).ShowMandatory()) + '/' +
          Format(Pg.GetField(458998437).ValidationErrorCount()) + '/' + Pg.GetField(458998437).Caption() + '/' + Pg.GetField(458998437).Value() + '/' +
          Pg.GetField(1256202291).Caption() + '/' + Pg.GetField(1256202291).Value() + '/' + Format(Pg.GetField(1256202291).Editable()) + '/' +
          Pg.GetField(849739938).Value() + '/' + Format(Pg.GetField(849739938).Visible()));
        Note('direct', Format(Pg.KPrice.Visible()) + '/' + Format(Pg.KPrice.Enabled()) + '/' + Format(Pg.KPrice.Editable()) + '/' +
          Format(Pg.KPrice.AsDecimal()) + '/' + Format(Pg.KPrice.HideValue()) + '/' + Format(Pg.KPrice.ShowMandatory()) + '/' +
          Format(Pg.KPrice.ValidationErrorCount()) + '/' + Pg.KPrice.Caption() + '/' + Pg.KPrice.Value() + '/' +
          Pg.KVar.Caption() + '/' + Pg.KVar.Value() + '/' + Format(Pg.KVar.Editable()) + '/' +
          Pg.KLabel.Value() + '/' + Format(Pg.KLabel.Visible()));
        Pg.GetField(458998437).AssertEquals(1.5);
        Pg.Close();
        Expect('byid', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
        Expect('direct', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
    end;

    // SetValue through GetField: the control by its name shows the value, and Close saves it.
    [Test]
    procedure Document_SetValueThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GetField(1598446625).SetValue('Zed');
        Note('shown', Pg.KName.Value() + '/' + Pg.GetField(1550870030).Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('shown', 'Zed/Zed');
        Expect('stored', 'Zed');
    end;

    // Fields in the containers, then the ids of the containers, a hidden field, groups and the part.
    [Test]
    procedure Document_ContainersThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('infixed', ReadDocument(Pg, 1312168537));
        Note('ingrid', ReadDocument(Pg, 1108843833));
        Note('incues', ReadDocument(Pg, 1310403948));
        Note('ininner', ReadDocument(Pg, 1550870030));
        Note('cues', ReadDocument(Pg, 455588632));
        Note('fixed', ReadDocument(Pg, 2073297950));
        Note('grid', ReadDocument(Pg, 1494458272));
        Note('hidden', ReadDocument(Pg, 1074539638));
        Note('group', ReadDocument(Pg, 100368155));
        Note('inner', ReadDocument(Pg, 1193661485));
        Note('part', ReadDocument(Pg, 821003374));
        Pg.Close();
        Expect('infixed', 'Alpha');
        Expect('ingrid', 'Alpha');
        Expect('incues', '0');
        Expect('ininner', 'Alpha');
        Expect('cues', '');
        Expect('fixed', '');
        Expect('grid', '');
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 1074539638 is not found on the page.');
        Expect('group', 'error TestFieldNotFound: The field with ID = 100368155 is not found on the page.');
        Expect('inner', 'error TestFieldNotFound: The field with ID = 1193661485 is not found on the page.');
        Expect('part', '');
    end;

    // Ids that find nothing: no control, an area, an action, an extension field by the id of the page, and a control of the host or of a part.
    [Test]
    procedure Document_OtherIdsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('missing', ReadDocument(Pg, 1617886884));
        Note('content', ReadDocument(Pg, 1580946306));
        Note('action', ReadDocument(Pg, 1844464970));
        Note('extbase', ReadDocument(Pg, 1015870137));
        Note('onhost', ReadDocument(Pg, 1518765365));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1617886884 is not found on the page.');
        Expect('content', 'error TestFieldNotFound: The field with ID = 1580946306 is not found on the page.');
        Expect('action', 'error TestFieldNotFound: The field with ID = 1844464970 is not found on the page.');
        Expect('extbase', 'error TestFieldNotFound: The field with ID = 1015870137 is not found on the page.');
        Expect('onhost', 'error TestFieldNotFound: The field with ID = 1518765365 is not found on the page.');
    end;

    // A field a page extension adds without an ApplicationArea, by the extension's id: BC 27 finds it, BC 28 does not.
    [Test]
    procedure Document_ExtensionFieldThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('ext', ReadDocument(Pg, 1015870137));
        Pg.Close();
#if BC28PLUS
        Expect('ext', 'error TestFieldNotFound: The field with ID = 1015870137 is not found on the page.');
#else
        Expect('ext', 'Alpha');
#endif
    end;

    [TryFunction]
    local procedure TryCardPart(var Pg: TestPage "LT GFI Kind Card Part"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadCardPart(var Pg: TestPage "LT GFI Kind Card Part"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryCardPart(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Every read-only call on the Decimal control, the label and the control bound to a page variable, by the id and by the name.
    [Test]
    procedure CardPart_ReadsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Card Part";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('byid', Format(Pg.GetField(1239345621).Visible()) + '/' + Format(Pg.GetField(1239345621).Enabled()) + '/' + Format(Pg.GetField(1239345621).Editable()) + '/' +
          Format(Pg.GetField(1239345621).AsDecimal()) + '/' + Format(Pg.GetField(1239345621).HideValue()) + '/' + Format(Pg.GetField(1239345621).ShowMandatory()) + '/' +
          Format(Pg.GetField(1239345621).ValidationErrorCount()) + '/' + Pg.GetField(1239345621).Caption() + '/' + Pg.GetField(1239345621).Value() + '/' +
          Pg.GetField(95875619).Caption() + '/' + Pg.GetField(95875619).Value() + '/' + Format(Pg.GetField(95875619).Editable()) + '/' +
          Pg.GetField(1996312080).Value() + '/' + Format(Pg.GetField(1996312080).Visible()));
        Note('direct', Format(Pg.KPrice.Visible()) + '/' + Format(Pg.KPrice.Enabled()) + '/' + Format(Pg.KPrice.Editable()) + '/' +
          Format(Pg.KPrice.AsDecimal()) + '/' + Format(Pg.KPrice.HideValue()) + '/' + Format(Pg.KPrice.ShowMandatory()) + '/' +
          Format(Pg.KPrice.ValidationErrorCount()) + '/' + Pg.KPrice.Caption() + '/' + Pg.KPrice.Value() + '/' +
          Pg.KVar.Caption() + '/' + Pg.KVar.Value() + '/' + Format(Pg.KVar.Editable()) + '/' +
          Pg.KLabel.Value() + '/' + Format(Pg.KLabel.Visible()));
        Pg.GetField(1239345621).AssertEquals(1.5);
        Pg.Close();
        Expect('byid', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
        Expect('direct', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
    end;

    // SetValue through GetField: the control by its name shows the value, and Close saves it.
    [Test]
    procedure CardPart_SetValueThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Card Part";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GetField(719694241).SetValue('Zed');
        Note('shown', Pg.KName.Value() + '/' + Pg.GetField(1850232912).Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('shown', 'Zed/Zed');
        Expect('stored', 'Zed');
    end;

    // Fields in the containers, then the ids of the containers, a hidden field, groups.
    [Test]
    procedure CardPart_ContainersThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Card Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('infixed', ReadCardPart(Pg, 108431831));
        Note('ingrid', ReadCardPart(Pg, 970507353));
        Note('incues', ReadCardPart(Pg, 1000734466));
        Note('ininner', ReadCardPart(Pg, 1850232912));
        Note('cues', ReadCardPart(Pg, 1162708922));
        Note('fixed', ReadCardPart(Pg, 374337392));
        Note('grid', ReadCardPart(Pg, 687042078));
        Note('hidden', ReadCardPart(Pg, 25968796));
        Note('group', ReadCardPart(Pg, 665169797));
        Note('inner', ReadCardPart(Pg, 1590624237));
        Pg.Close();
        Expect('infixed', 'Alpha');
        Expect('ingrid', 'Alpha');
        Expect('incues', '0');
        Expect('ininner', 'Alpha');
        Expect('cues', '');
        Expect('fixed', '');
        Expect('grid', '');
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 25968796 is not found on the page.');
        Expect('group', 'error TestFieldNotFound: The field with ID = 665169797 is not found on the page.');
        Expect('inner', 'error TestFieldNotFound: The field with ID = 1590624237 is not found on the page.');
    end;

    // Ids that find nothing: no control, an area, an action, an extension field by the id of the page, and a control of the host or of a part.
    [Test]
    procedure CardPart_OtherIdsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Card Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('missing', ReadCardPart(Pg, 1484731774));
        Note('content', ReadCardPart(Pg, 920690156));
        Note('action', ReadCardPart(Pg, 317781080));
        Note('extbase', ReadCardPart(Pg, 559794215));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 1484731774 is not found on the page.');
        Expect('content', 'error TestFieldNotFound: The field with ID = 920690156 is not found on the page.');
        Expect('action', 'error TestFieldNotFound: The field with ID = 317781080 is not found on the page.');
        Expect('extbase', 'error TestFieldNotFound: The field with ID = 559794215 is not found on the page.');
    end;

    // A field a page extension adds without an ApplicationArea, by the extension's id: BC 27 finds it, BC 28 does not.
    [Test]
    procedure CardPart_ExtensionFieldThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Card Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('ext', ReadCardPart(Pg, 559794215));
        Pg.Close();
#if BC28PLUS
        Expect('ext', 'error TestFieldNotFound: The field with ID = 559794215 is not found on the page.');
#else
        Expect('ext', 'Alpha');
#endif
    end;

    [TryFunction]
    local procedure TryListPart(var Pg: TestPage "LT GFI Kind List Part"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadListPart(var Pg: TestPage "LT GFI Kind List Part"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryListPart(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Every read-only call on the Decimal control, the label and the control bound to a page variable, by the id and by the name.
    [Test]
    procedure ListPart_ReadsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List Part";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('byid', Format(Pg.GetField(2096560225).Visible()) + '/' + Format(Pg.GetField(2096560225).Enabled()) + '/' + Format(Pg.GetField(2096560225).Editable()) + '/' +
          Format(Pg.GetField(2096560225).AsDecimal()) + '/' + Format(Pg.GetField(2096560225).HideValue()) + '/' + Format(Pg.GetField(2096560225).ShowMandatory()) + '/' +
          Format(Pg.GetField(2096560225).ValidationErrorCount()) + '/' + Pg.GetField(2096560225).Caption() + '/' + Pg.GetField(2096560225).Value() + '/' +
          Pg.GetField(387735831).Caption() + '/' + Pg.GetField(387735831).Value() + '/' + Format(Pg.GetField(387735831).Editable()) + '/' +
          Pg.GetField(1157212604).Value() + '/' + Format(Pg.GetField(1157212604).Visible()));
        Note('direct', Format(Pg.KPrice.Visible()) + '/' + Format(Pg.KPrice.Enabled()) + '/' + Format(Pg.KPrice.Editable()) + '/' +
          Format(Pg.KPrice.AsDecimal()) + '/' + Format(Pg.KPrice.HideValue()) + '/' + Format(Pg.KPrice.ShowMandatory()) + '/' +
          Format(Pg.KPrice.ValidationErrorCount()) + '/' + Pg.KPrice.Caption() + '/' + Pg.KPrice.Value() + '/' +
          Pg.KVar.Caption() + '/' + Pg.KVar.Value() + '/' + Format(Pg.KVar.Editable()) + '/' +
          Pg.KLabel.Value() + '/' + Format(Pg.KLabel.Visible()));
        Pg.GetField(2096560225).AssertEquals(1.5);
        Pg.Close();
        Expect('byid', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
        Expect('direct', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
    end;

    // SetValue through GetField: the control by its name shows the value, and Close saves it.
    [Test]
    procedure ListPart_SetValueThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List Part";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GetField(1518765365).SetValue('Zed');
        Note('shown', Pg.KName.Value() + '/' + Pg.GetField(410799780).Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('shown', 'Zed/Zed');
        Expect('stored', 'Zed');
    end;

    // Fields in the containers, then the ids of the containers, a hidden field, groups, the repeater.
    [Test]
    procedure ListPart_ContainersThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('infixed', ReadListPart(Pg, 1534658077));
        Note('ingrid', ReadListPart(Pg, 2042983987));
        Note('incues', ReadListPart(Pg, 121750890));
        Note('ininner', ReadListPart(Pg, 410799780));
        Note('cues', ReadListPart(Pg, 797771218));
        Note('fixed', ReadListPart(Pg, 1186020988));
        Note('grid', ReadListPart(Pg, 861725878));
        Note('hidden', ReadListPart(Pg, 940135216));
        Note('group', ReadListPart(Pg, 180225809));
        Note('inner', ReadListPart(Pg, 148735559));
        Note('repeater', ReadListPart(Pg, 2135269392));
        Pg.Close();
        Expect('infixed', 'Alpha');
        Expect('ingrid', 'Alpha');
        Expect('incues', '0');
        Expect('ininner', 'Alpha');
        Expect('cues', '');
        Expect('fixed', '');
        Expect('grid', '');
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 940135216 is not found on the page.');
        Expect('group', 'error TestFieldNotFound: The field with ID = 180225809 is not found on the page.');
        Expect('inner', 'error TestFieldNotFound: The field with ID = 148735559 is not found on the page.');
        Expect('repeater', 'error TestFieldNotFound: The field with ID = 2135269392 is not found on the page.');
    end;

    // Ids that find nothing: no control, an area, an action, an extension field by the id of the page, and a control of the host or of a part.
    [Test]
    procedure ListPart_OtherIdsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('missing', ReadListPart(Pg, 457585034));
        Note('content', ReadListPart(Pg, 1536843336));
        Note('action', ReadListPart(Pg, 1945463876));
        Note('extbase', ReadListPart(Pg, 1272606253));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 457585034 is not found on the page.');
        Expect('content', 'error TestFieldNotFound: The field with ID = 1536843336 is not found on the page.');
        Expect('action', 'error TestFieldNotFound: The field with ID = 1945463876 is not found on the page.');
        Expect('extbase', 'error TestFieldNotFound: The field with ID = 1272606253 is not found on the page.');
    end;

    // A field a page extension adds without an ApplicationArea, by the extension's id: BC 27 finds it, BC 28 does not.
    [Test]
    procedure ListPart_ExtensionFieldThroughGetField()
    var
        Pg: TestPage "LT GFI Kind List Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('ext', ReadListPart(Pg, 1272606253));
        Pg.Close();
#if BC28PLUS
        Expect('ext', 'error TestFieldNotFound: The field with ID = 1272606253 is not found on the page.');
#else
        Expect('ext', 'Alpha');
#endif
    end;

    [TryFunction]
    local procedure TryListPartOfCard(var Pg: TestPage "LT GFI Kind Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Lines.GetField(Id).Value();
    end;

    local procedure ReadListPartOfCard(var Pg: TestPage "LT GFI Kind Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryListPartOfCard(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Every read-only call on the Decimal control, the label and the control bound to a page variable, by the id and by the name.
    [Test]
    procedure ListPartOfCard_ReadsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('byid', Format(Pg.Lines.GetField(2096560225).Visible()) + '/' + Format(Pg.Lines.GetField(2096560225).Enabled()) + '/' + Format(Pg.Lines.GetField(2096560225).Editable()) + '/' +
          Format(Pg.Lines.GetField(2096560225).AsDecimal()) + '/' + Format(Pg.Lines.GetField(2096560225).HideValue()) + '/' + Format(Pg.Lines.GetField(2096560225).ShowMandatory()) + '/' +
          Format(Pg.Lines.GetField(2096560225).ValidationErrorCount()) + '/' + Pg.Lines.GetField(2096560225).Caption() + '/' + Pg.Lines.GetField(2096560225).Value() + '/' +
          Pg.Lines.GetField(387735831).Caption() + '/' + Pg.Lines.GetField(387735831).Value() + '/' + Format(Pg.Lines.GetField(387735831).Editable()) + '/' +
          Pg.Lines.GetField(1157212604).Value() + '/' + Format(Pg.Lines.GetField(1157212604).Visible()));
        Note('direct', Format(Pg.Lines.KPrice.Visible()) + '/' + Format(Pg.Lines.KPrice.Enabled()) + '/' + Format(Pg.Lines.KPrice.Editable()) + '/' +
          Format(Pg.Lines.KPrice.AsDecimal()) + '/' + Format(Pg.Lines.KPrice.HideValue()) + '/' + Format(Pg.Lines.KPrice.ShowMandatory()) + '/' +
          Format(Pg.Lines.KPrice.ValidationErrorCount()) + '/' + Pg.Lines.KPrice.Caption() + '/' + Pg.Lines.KPrice.Value() + '/' +
          Pg.Lines.KVar.Caption() + '/' + Pg.Lines.KVar.Value() + '/' + Format(Pg.Lines.KVar.Editable()) + '/' +
          Pg.Lines.KLabel.Value() + '/' + Format(Pg.Lines.KLabel.Visible()));
        Pg.Lines.GetField(2096560225).AssertEquals(1.5);
        Pg.Close();
        Expect('byid', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
        Expect('direct', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
    end;

    // SetValue through GetField: the control by its name shows the value, and Close saves it.
    [Test]
    procedure ListPartOfCard_SetValueThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Host";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lines.GetField(1518765365).SetValue('Zed');
        Note('shown', Pg.Lines.KName.Value() + '/' + Pg.Lines.GetField(410799780).Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('shown', 'Zed/Zed');
        Expect('stored', 'Zed');
    end;

    // Fields in the containers, then the ids of the containers, a hidden field, groups, the repeater.
    [Test]
    procedure ListPartOfCard_ContainersThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('infixed', ReadListPartOfCard(Pg, 1534658077));
        Note('ingrid', ReadListPartOfCard(Pg, 2042983987));
        Note('ininner', ReadListPartOfCard(Pg, 410799780));
        Note('cues', ReadListPartOfCard(Pg, 797771218));
        Note('fixed', ReadListPartOfCard(Pg, 1186020988));
        Note('grid', ReadListPartOfCard(Pg, 861725878));
        Note('hidden', ReadListPartOfCard(Pg, 940135216));
        Note('group', ReadListPartOfCard(Pg, 180225809));
        Note('inner', ReadListPartOfCard(Pg, 148735559));
        Note('repeater', ReadListPartOfCard(Pg, 2135269392));
        Pg.Close();
        Expect('infixed', 'Alpha');
        Expect('ingrid', 'Alpha');
        Expect('ininner', 'Alpha');
        Expect('cues', '');
        Expect('fixed', '');
        Expect('grid', '');
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 940135216 is not found on the page.');
        Expect('group', 'error TestFieldNotFound: The field with ID = 180225809 is not found on the page.');
        Expect('inner', 'error TestFieldNotFound: The field with ID = 148735559 is not found on the page.');
        Expect('repeater', 'error TestFieldNotFound: The field with ID = 2135269392 is not found on the page.');
    end;

    [Test]
    procedure ListPartOfCard_CueFieldThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('incues', ReadListPartOfCard(Pg, 121750890));
        Pg.Close();
        Expect('incues', '0');
    end;

    // Ids that find nothing: no control, an area, an action, an extension field by the id of the page, and a control of the host or of a part.
    [Test]
    procedure ListPartOfCard_OtherIdsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('missing', ReadListPartOfCard(Pg, 457585034));
        Note('content', ReadListPartOfCard(Pg, 1536843336));
        Note('action', ReadListPartOfCard(Pg, 1945463876));
        Note('extbase', ReadListPartOfCard(Pg, 1272606253));
        Note('onpart', ReadListPartOfCard(Pg, 1847369477));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 457585034 is not found on the page.');
        Expect('content', 'error TestFieldNotFound: The field with ID = 1536843336 is not found on the page.');
        Expect('action', 'error TestFieldNotFound: The field with ID = 1945463876 is not found on the page.');
        Expect('extbase', 'error TestFieldNotFound: The field with ID = 1272606253 is not found on the page.');
        Expect('onpart', 'error TestFieldNotFound: The field with ID = 1847369477 is not found on the page.');
    end;

    // A field a page extension adds without an ApplicationArea, by the extension's id: BC 27 finds it, BC 28 does not.
    [Test]
    procedure ListPartOfCard_ExtensionFieldThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('ext', ReadListPartOfCard(Pg, 1272606253));
        Pg.Close();
#if BC28PLUS
        Expect('ext', 'error TestFieldNotFound: The field with ID = 1272606253 is not found on the page.');
#else
        Expect('ext', 'Alpha');
#endif
    end;

    [TryFunction]
    local procedure TryListPartOfDocument(var Pg: TestPage "LT GFI Kind Doc"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Lines.GetField(Id).Value();
    end;

    local procedure ReadListPartOfDocument(var Pg: TestPage "LT GFI Kind Doc"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TryListPartOfDocument(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Every read-only call on the Decimal control, the label and the control bound to a page variable, by the id and by the name.
    [Test]
    procedure ListPartOfDocument_ReadsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenEdit();
        Note('byid', Format(Pg.Lines.GetField(2096560225).Visible()) + '/' + Format(Pg.Lines.GetField(2096560225).Enabled()) + '/' + Format(Pg.Lines.GetField(2096560225).Editable()) + '/' +
          Format(Pg.Lines.GetField(2096560225).AsDecimal()) + '/' + Format(Pg.Lines.GetField(2096560225).HideValue()) + '/' + Format(Pg.Lines.GetField(2096560225).ShowMandatory()) + '/' +
          Format(Pg.Lines.GetField(2096560225).ValidationErrorCount()) + '/' + Pg.Lines.GetField(2096560225).Caption() + '/' + Pg.Lines.GetField(2096560225).Value() + '/' +
          Pg.Lines.GetField(387735831).Caption() + '/' + Pg.Lines.GetField(387735831).Value() + '/' + Format(Pg.Lines.GetField(387735831).Editable()) + '/' +
          Pg.Lines.GetField(1157212604).Value() + '/' + Format(Pg.Lines.GetField(1157212604).Visible()));
        Note('direct', Format(Pg.Lines.KPrice.Visible()) + '/' + Format(Pg.Lines.KPrice.Enabled()) + '/' + Format(Pg.Lines.KPrice.Editable()) + '/' +
          Format(Pg.Lines.KPrice.AsDecimal()) + '/' + Format(Pg.Lines.KPrice.HideValue()) + '/' + Format(Pg.Lines.KPrice.ShowMandatory()) + '/' +
          Format(Pg.Lines.KPrice.ValidationErrorCount()) + '/' + Pg.Lines.KPrice.Caption() + '/' + Pg.Lines.KPrice.Value() + '/' +
          Pg.Lines.KVar.Caption() + '/' + Pg.Lines.KVar.Value() + '/' + Format(Pg.Lines.KVar.Editable()) + '/' +
          Pg.Lines.KLabel.Value() + '/' + Format(Pg.Lines.KLabel.Visible()));
        Pg.Lines.GetField(2096560225).AssertEquals(1.5);
        Pg.Close();
        Expect('byid', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
        Expect('direct', 'Yes/Yes/Yes/1.5/No/No/0/Unit Price/1.50/Var Text/G-R1/Yes/Info/Yes');
    end;

    // SetValue through GetField: the control by its name shows the value, and Close saves it.
    [Test]
    procedure ListPartOfDocument_SetValueThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lines.GetField(1518765365).SetValue('Zed');
        Note('shown', Pg.Lines.KName.Value() + '/' + Pg.Lines.GetField(410799780).Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('shown', 'Zed/Zed');
        Expect('stored', 'Zed');
    end;

    // Fields in the containers, then the ids of the containers, a hidden field, groups, the repeater.
    [Test]
    procedure ListPartOfDocument_ContainersThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('infixed', ReadListPartOfDocument(Pg, 1534658077));
        Note('ingrid', ReadListPartOfDocument(Pg, 2042983987));
        Note('ininner', ReadListPartOfDocument(Pg, 410799780));
        Note('cues', ReadListPartOfDocument(Pg, 797771218));
        Note('fixed', ReadListPartOfDocument(Pg, 1186020988));
        Note('grid', ReadListPartOfDocument(Pg, 861725878));
        Note('hidden', ReadListPartOfDocument(Pg, 940135216));
        Note('group', ReadListPartOfDocument(Pg, 180225809));
        Note('inner', ReadListPartOfDocument(Pg, 148735559));
        Note('repeater', ReadListPartOfDocument(Pg, 2135269392));
        Pg.Close();
        Expect('infixed', 'Alpha');
        Expect('ingrid', 'Alpha');
        Expect('ininner', 'Alpha');
        Expect('cues', '');
        Expect('fixed', '');
        Expect('grid', '');
        Expect('hidden', 'error TestFieldNotFound: The field with ID = 940135216 is not found on the page.');
        Expect('group', 'error TestFieldNotFound: The field with ID = 180225809 is not found on the page.');
        Expect('inner', 'error TestFieldNotFound: The field with ID = 148735559 is not found on the page.');
        Expect('repeater', 'error TestFieldNotFound: The field with ID = 2135269392 is not found on the page.');
    end;

    [Test]
    procedure ListPartOfDocument_CueFieldThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('incues', ReadListPartOfDocument(Pg, 121750890));
        Pg.Close();
        Expect('incues', '0');
    end;

    // Ids that find nothing: no control, an area, an action, an extension field by the id of the page, and a control of the host or of a part.
    [Test]
    procedure ListPartOfDocument_OtherIdsThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('missing', ReadListPartOfDocument(Pg, 457585034));
        Note('content', ReadListPartOfDocument(Pg, 1536843336));
        Note('action', ReadListPartOfDocument(Pg, 1945463876));
        Note('extbase', ReadListPartOfDocument(Pg, 1272606253));
        Note('onpart', ReadListPartOfDocument(Pg, 1598446625));
        Pg.Close();
        Expect('missing', 'error TestFieldNotFound: The field with ID = 457585034 is not found on the page.');
        Expect('content', 'error TestFieldNotFound: The field with ID = 1536843336 is not found on the page.');
        Expect('action', 'error TestFieldNotFound: The field with ID = 1945463876 is not found on the page.');
        Expect('extbase', 'error TestFieldNotFound: The field with ID = 1272606253 is not found on the page.');
        Expect('onpart', 'error TestFieldNotFound: The field with ID = 1598446625 is not found on the page.');
    end;

    // A field a page extension adds without an ApplicationArea, by the extension's id: BC 27 finds it, BC 28 does not.
    [Test]
    procedure ListPartOfDocument_ExtensionFieldThroughGetField()
    var
        Pg: TestPage "LT GFI Kind Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('ext', ReadListPartOfDocument(Pg, 1272606253));
        Pg.Close();
#if BC28PLUS
        Expect('ext', 'error TestFieldNotFound: The field with ID = 1272606253 is not found on the page.');
#else
        Expect('ext', 'Alpha');
#endif
    end;

    // The setter form of Value on what GetField finds: a field of a Card, a field of a Worksheet, and the part of a Card.
    [TryFunction]
    local procedure TryAssignCard(var Pg: TestPage "LT GFI Card")
    begin
        Pg.GetField(201861513).Value := 'Zed';
    end;

    [Test]
    procedure Card_ValueAssignedThroughGetField()
    var
        Pg: TestPage "LT GFI Card";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        ClearLastError();
        if TryAssignCard(Pg) then
            Note('assigned', 'ok')
        else
            Note('assigned', Failure());
        Note('shown', Pg.Name.Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('assigned', 'ok');
        Expect('shown', 'Zed');
        Expect('stored', 'Zed');
    end;

    [TryFunction]
    local procedure TryAssignWorksheet(var Pg: TestPage "LT GFI Worksheet")
    begin
        Pg.GetField(2044414625).Value := 'Zed';
    end;

    [Test]
    procedure Worksheet_ValueAssignedThroughGetField()
    var
        Pg: TestPage "LT GFI Worksheet";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        ClearLastError();
        if TryAssignWorksheet(Pg) then
            Note('assigned', 'ok')
        else
            Note('assigned', Failure());
        Note('shown', Pg.Name.Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('assigned', 'ok');
        Expect('shown', 'Zed');
        Expect('stored', 'Zed');
    end;

    [TryFunction]
    local procedure TryAssignPartOfCard(var Pg: TestPage "LT GFI Card")
    begin
        Pg.GetField(2105193259).Value := 'Zed';
    end;

    [Test]
    procedure PartOfCard_ValueAssignedThroughGetField()
    var
        Pg: TestPage "LT GFI Card";
        Row: Record "LT GFI Row";
    begin
        Initialize();
        Pg.OpenEdit();
        ClearLastError();
        if TryAssignPartOfCard(Pg) then
            Note('assigned', 'ok')
        else
            Note('assigned', Failure());
        Note('shown', Pg.Name.Value());
        Pg.Close();
        Row.Get('R1');
        Note('stored', Row.Name);
        Expect('assigned', 'ok');
        Expect('shown', 'Alpha');
        Expect('stored', 'Alpha');
    end;

    [TryFunction]
    local procedure TrySourceCard(var Pg: TestPage "LT GFI Cue Source"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadSourceCard(var Pg: TestPage "LT GFI Cue Source"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySourceCard(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Each control by its name, then through GetField; the control bound to an expression in tests of its own.
    [Test]
    procedure CueSourcesCard_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Source";
    begin
        Initialize();
        Pg.OpenView();
        Note('VarText', Pg.VarText.Value() + '|' + ReadSourceCard(Pg, 428954893));
        Note('VarCode', Pg.VarCode.Value() + '|' + ReadSourceCard(Pg, 2119789035));
        Note('VarInt', Pg.VarInt.Value() + '|' + ReadSourceCard(Pg, 269582525));
        Note('VarDec', Pg.VarDec.Value() + '|' + ReadSourceCard(Pg, 581147684));
        Note('VarBool', Pg.VarBool.Value() + '|' + ReadSourceCard(Pg, 72116656));
        Note('VarDay', Pg.VarDay.Value() + '|' + ReadSourceCard(Pg, 694610990));
        Note('VarBig', Pg.VarBig.Value() + '|' + ReadSourceCard(Pg, 2126379218));
        Note('VarOpt', Pg.VarOpt.Value() + '|' + ReadSourceCard(Pg, 380034187));
        Note('VarAt', Pg.VarAt.Value() + '|' + ReadSourceCard(Pg, 1517405523));
        Note('VarStamp', Pg.VarStamp.Value() + '|' + ReadSourceCard(Pg, 1260609613));
        Note('VarGuid', Pg.VarGuid.Value() + '|' + ReadSourceCard(Pg, 2102589615));
        Note('VarKind', Pg.VarKind.Value() + '|' + ReadSourceCard(Pg, 624875802));
        Note('VarSpan', Pg.VarSpan.Value() + '|' + ReadSourceCard(Pg, 197846522));
        Note('LabelText', Pg.LabelText.Value() + '|' + ReadSourceCard(Pg, 750891616));
        Note('FlowText', Pg.FlowText.Value() + '|' + ReadSourceCard(Pg, 1259123828));
        Note('FlowFlag', Pg.FlowFlag.Value() + '|' + ReadSourceCard(Pg, 923636453));
        Note('FlowCount', Pg.FlowCount.Value() + '|' + ReadSourceCard(Pg, 1675286998));
        Note('DozenKind', Pg.DozenKind.Value() + '|' + ReadSourceCard(Pg, 477625673));
        Note('TopKind', Pg.TopKind.Value() + '|' + ReadSourceCard(Pg, 1326965512));
        Note('BigKind', Pg.BigKind.Value() + '|' + ReadSourceCard(Pg, 1628441161));
        Note('Int12', Pg.Int12.Value() + '|' + ReadSourceCard(Pg, 1721809755));
        Note('Int999', Pg.Int999.Value() + '|' + ReadSourceCard(Pg, 1870856975));
        Note('Int1000', Pg.Int1000.Value() + '|' + ReadSourceCard(Pg, 1310453063));
        Note('IntMillion', Pg.IntMillion.Value() + '|' + ReadSourceCard(Pg, 849893396));
        Note('IntMinus5', Pg.IntMinus5.Value() + '|' + ReadSourceCard(Pg, 1290784999));
        Note('IntMinus99', Pg.IntMinus99.Value() + '|' + ReadSourceCard(Pg, 685931676));
        Note('IntMinus100', Pg.IntMinus100.Value() + '|' + ReadSourceCard(Pg, 287963885));
        Note('IntMinus999', Pg.IntMinus999.Value() + '|' + ReadSourceCard(Pg, 731234733));
        Note('IntMinus1000', Pg.IntMinus1000.Value() + '|' + ReadSourceCard(Pg, 813746523));
        Note('WideVarText', Pg.WideVarText.Value() + '|' + ReadSourceCard(Pg, 1231740692));
        Note('WideVarCode', Pg.WideVarCode.Value() + '|' + ReadSourceCard(Pg, 333896780));
        Note('WideVarInt', Pg.WideVarInt.Value() + '|' + ReadSourceCard(Pg, 637047438));
        Note('WideVarDec', Pg.WideVarDec.Value() + '|' + ReadSourceCard(Pg, 939809533));
        Note('WideVarBool', Pg.WideVarBool.Value() + '|' + ReadSourceCard(Pg, 1150444631));
        Note('WideFlowText', Pg.WideFlowText.Value() + '|' + ReadSourceCard(Pg, 324471221));
        Note('WideInt999', Pg.WideInt999.Value() + '|' + ReadSourceCard(Pg, 275131710));
        Note('WideInt1000', Pg.WideInt1000.Value() + '|' + ReadSourceCard(Pg, 2060213746));
        Note('WideIntMinus1000', Pg.WideIntMinus1000.Value() + '|' + ReadSourceCard(Pg, 229155482));
        Note('WideLabel', Pg.WideLabel.Value() + '|' + ReadSourceCard(Pg, 194362482));
        Note('ExtCode', Pg.ExtCode.Value());
        Note('ExtKind', Pg.ExtKind.Value());
        Note('ExtCount', Pg.ExtCount.Value());
        Pg.Close();
        Expect('VarText', '0|0');
        Expect('VarCode', '0|0');
        Expect('VarInt', '5|5');
        Expect('VarDec', '1.50|1.50');
        Expect('VarBool', '0|0');
        Expect('VarDay', '0|0');
        Expect('VarBig', '0|0');
        Expect('VarOpt', '1|1');
        Expect('VarAt', '0|0');
        Expect('VarStamp', '0|0');
        Expect('VarGuid', '0|0');
        Expect('VarKind', '1|1');
        Expect('VarSpan', '0|0');
        Expect('LabelText', 'Info|Info');
        Expect('FlowText', '0|0');
        Expect('FlowFlag', '0|0');
        Expect('FlowCount', '1|1');
        Expect('DozenKind', '12|12');
        Expect('TopKind', '999|999');
        Expect('BigKind', '999+|999+');
        Expect('Int12', '12|12');
        Expect('Int999', '999|999');
        Expect('Int1000', '999+|999+');
        Expect('IntMillion', '999+|999+');
        Expect('IntMinus5', '-5|-5');
        Expect('IntMinus99', '-99|-99');
        Expect('IntMinus100', '999+|999+');
        Expect('IntMinus999', '999+|999+');
        Expect('IntMinus1000', '999+|999+');
        Expect('WideVarText', '0|0');
        Expect('WideVarCode', '0|0');
        Expect('WideVarInt', '5|5');
        Expect('WideVarDec', '1.50|1.50');
        Expect('WideVarBool', '0|0');
        Expect('WideFlowText', '0|0');
        Expect('WideInt999', '999|999');
        Expect('WideInt1000', '999+|999+');
        Expect('WideIntMinus1000', '999+|999+');
        Expect('WideLabel', 'Info|Info');
        Expect('ExtCode', '0');
        Expect('ExtKind', '999+');
        Expect('ExtCount', '1');
    end;

    [Test]
    procedure CueSourcesCard_ExpressionByName()
    var
        Pg: TestPage "LT GFI Cue Source";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', Pg.ExprText.Value());
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [Test]
    procedure CueSourcesCard_ExpressionById()
    var
        Pg: TestPage "LT GFI Cue Source";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', ReadSourceCard(Pg, 1660071535));
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [TryFunction]
    local procedure TrySourceCPart(var Pg: TestPage "LT GFI Cue Source Part"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadSourceCPart(var Pg: TestPage "LT GFI Cue Source Part"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySourceCPart(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Each control by its name, then through GetField; the control bound to an expression in tests of its own.
    [Test]
    procedure CueSourcesCardPart_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Source Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('VarText', Pg.VarText.Value() + '|' + ReadSourceCPart(Pg, 1527468952));
        Note('VarCode', Pg.VarCode.Value() + '|' + ReadSourceCPart(Pg, 254905472));
        Note('VarInt', Pg.VarInt.Value() + '|' + ReadSourceCPart(Pg, 860524190));
        Note('VarDec', Pg.VarDec.Value() + '|' + ReadSourceCPart(Pg, 369476817));
        Note('VarBool', Pg.VarBool.Value() + '|' + ReadSourceCPart(Pg, 1962634677));
        Note('VarDay', Pg.VarDay.Value() + '|' + ReadSourceCPart(Pg, 1378938607));
        Note('VarBig', Pg.VarBig.Value() + '|' + ReadSourceCPart(Pg, 459590655));
        Note('VarOpt', Pg.VarOpt.Value() + '|' + ReadSourceCPart(Pg, 144579146));
        Note('VarAt', Pg.VarAt.Value() + '|' + ReadSourceCPart(Pg, 929211672));
        Note('VarStamp', Pg.VarStamp.Value() + '|' + ReadSourceCPart(Pg, 1830917502));
        Note('VarGuid', Pg.VarGuid.Value() + '|' + ReadSourceCPart(Pg, 732461898));
        Note('VarKind', Pg.VarKind.Value() + '|' + ReadSourceCPart(Pg, 377434157));
        Note('VarSpan', Pg.VarSpan.Value() + '|' + ReadSourceCPart(Pg, 859333711));
        Note('LabelText', Pg.LabelText.Value() + '|' + ReadSourceCPart(Pg, 79556885));
        Note('FlowText', Pg.FlowText.Value() + '|' + ReadSourceCPart(Pg, 24117863));
        Note('FlowFlag', Pg.FlowFlag.Value() + '|' + ReadSourceCPart(Pg, 1678809786));
        Note('FlowCount', Pg.FlowCount.Value() + '|' + ReadSourceCPart(Pg, 44268943));
        Note('DozenKind', Pg.DozenKind.Value() + '|' + ReadSourceCPart(Pg, 1705763730));
        Note('TopKind', Pg.TopKind.Value() + '|' + ReadSourceCPart(Pg, 1457469907));
        Note('BigKind', Pg.BigKind.Value() + '|' + ReadSourceCPart(Pg, 495854204));
        Note('Int12', Pg.Int12.Value() + '|' + ReadSourceCPart(Pg, 218397760));
        Note('Int999', Pg.Int999.Value() + '|' + ReadSourceCPart(Pg, 841828014));
        Note('Int1000', Pg.Int1000.Value() + '|' + ReadSourceCPart(Pg, 769191314));
        Note('IntMillion', Pg.IntMillion.Value() + '|' + ReadSourceCPart(Pg, 842297257));
        Note('IntMinus5', Pg.IntMinus5.Value() + '|' + ReadSourceCPart(Pg, 1206528878));
        Note('IntMinus99', Pg.IntMinus99.Value() + '|' + ReadSourceCPart(Pg, 722441185));
        Note('IntMinus100', Pg.IntMinus100.Value() + '|' + ReadSourceCPart(Pg, 1972362058));
        Note('IntMinus999', Pg.IntMinus999.Value() + '|' + ReadSourceCPart(Pg, 1718777750));
        Note('IntMinus1000', Pg.IntMinus1000.Value() + '|' + ReadSourceCPart(Pg, 1718802166));
        Note('WideVarText', Pg.WideVarText.Value() + '|' + ReadSourceCPart(Pg, 1853054289));
        Note('WideVarCode', Pg.WideVarCode.Value() + '|' + ReadSourceCPart(Pg, 896896953));
        Note('WideVarInt', Pg.WideVarInt.Value() + '|' + ReadSourceCPart(Pg, 1404772865));
        Note('WideVarDec', Pg.WideVarDec.Value() + '|' + ReadSourceCPart(Pg, 506701120));
        Note('WideVarBool', Pg.WideVarBool.Value() + '|' + ReadSourceCPart(Pg, 836693268));
        Note('WideFlowText', Pg.WideFlowText.Value() + '|' + ReadSourceCPart(Pg, 1730067128));
        Note('WideInt999', Pg.WideInt999.Value() + '|' + ReadSourceCPart(Pg, 1218472653));
        Note('WideInt1000', Pg.WideInt1000.Value() + '|' + ReadSourceCPart(Pg, 1957532795));
        Note('WideIntMinus1000', Pg.WideIntMinus1000.Value() + '|' + ReadSourceCPart(Pg, 287020281));
        Note('WideLabel', Pg.WideLabel.Value() + '|' + ReadSourceCPart(Pg, 1370312409));
        Pg.Close();
        Expect('VarText', '0|0');
        Expect('VarCode', '0|0');
        Expect('VarInt', '5|5');
        Expect('VarDec', '1.50|1.50');
        Expect('VarBool', '0|0');
        Expect('VarDay', '0|0');
        Expect('VarBig', '0|0');
        Expect('VarOpt', '1|1');
        Expect('VarAt', '0|0');
        Expect('VarStamp', '0|0');
        Expect('VarGuid', '0|0');
        Expect('VarKind', '1|1');
        Expect('VarSpan', '0|0');
        Expect('LabelText', 'Info|Info');
        Expect('FlowText', '0|0');
        Expect('FlowFlag', '0|0');
        Expect('FlowCount', '1|1');
        Expect('DozenKind', '12|12');
        Expect('TopKind', '999|999');
        Expect('BigKind', '999+|999+');
        Expect('Int12', '12|12');
        Expect('Int999', '999|999');
        Expect('Int1000', '999+|999+');
        Expect('IntMillion', '999+|999+');
        Expect('IntMinus5', '-5|-5');
        Expect('IntMinus99', '-99|-99');
        Expect('IntMinus100', '999+|999+');
        Expect('IntMinus999', '999+|999+');
        Expect('IntMinus1000', '999+|999+');
        Expect('WideVarText', '0|0');
        Expect('WideVarCode', '0|0');
        Expect('WideVarInt', '5|5');
        Expect('WideVarDec', '1.50|1.50');
        Expect('WideVarBool', '0|0');
        Expect('WideFlowText', '0|0');
        Expect('WideInt999', '999|999');
        Expect('WideInt1000', '999+|999+');
        Expect('WideIntMinus1000', '999+|999+');
        Expect('WideLabel', 'Info|Info');
    end;

    [Test]
    procedure CueSourcesCardPart_ExpressionByName()
    var
        Pg: TestPage "LT GFI Cue Source Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', Pg.ExprText.Value());
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [Test]
    procedure CueSourcesCardPart_ExpressionById()
    var
        Pg: TestPage "LT GFI Cue Source Part";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', ReadSourceCPart(Pg, 2024441486));
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [TryFunction]
    local procedure TrySourceList(var Pg: TestPage "LT GFI Cue Source List"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadSourceList(var Pg: TestPage "LT GFI Cue Source List"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySourceList(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Each control by its name, then through GetField; the control bound to an expression in tests of its own.
    [Test]
    procedure CueSourcesList_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Source List";
    begin
        Initialize();
        Pg.OpenView();
        Note('VarText', Pg.VarText.Value() + '|' + ReadSourceList(Pg, 1397998782));
        Note('VarCode', Pg.VarCode.Value() + '|' + ReadSourceList(Pg, 1608434342));
        Note('VarInt', Pg.VarInt.Value() + '|' + ReadSourceList(Pg, 939351276));
        Note('VarDec', Pg.VarDec.Value() + '|' + ReadSourceList(Pg, 1536260443));
        Note('VarBool', Pg.VarBool.Value() + '|' + ReadSourceList(Pg, 1558170785));
        Note('VarDay', Pg.VarDay.Value() + '|' + ReadSourceList(Pg, 1608147045));
        Note('VarBig', Pg.VarBig.Value() + '|' + ReadSourceList(Pg, 269888053));
        Note('VarOpt', Pg.VarOpt.Value() + '|' + ReadSourceList(Pg, 1013522588));
        Note('VarAt', Pg.VarAt.Value() + '|' + ReadSourceList(Pg, 728566306));
        Note('VarStamp', Pg.VarStamp.Value() + '|' + ReadSourceList(Pg, 266767140));
        Note('VarGuid', Pg.VarGuid.Value() + '|' + ReadSourceList(Pg, 170080160));
        Note('VarKind', Pg.VarKind.Value() + '|' + ReadSourceList(Pg, 1180785479));
        Note('VarSpan', Pg.VarSpan.Value() + '|' + ReadSourceList(Pg, 277865077));
        Note('LabelText', Pg.LabelText.Value() + '|' + ReadSourceList(Pg, 885469761));
        Note('FlowText', Pg.FlowText.Value() + '|' + ReadSourceList(Pg, 555344909));
        Note('FlowFlag', Pg.FlowFlag.Value() + '|' + ReadSourceList(Pg, 311974796));
        Note('FlowCount', Pg.FlowCount.Value() + '|' + ReadSourceList(Pg, 1009755045));
        Note('DozenKind', Pg.DozenKind.Value() + '|' + ReadSourceList(Pg, 953426120));
        Note('TopKind', Pg.TopKind.Value() + '|' + ReadSourceList(Pg, 926283687));
        Note('BigKind', Pg.BigKind.Value() + '|' + ReadSourceList(Pg, 716137818));
        Note('Int12', Pg.Int12.Value() + '|' + ReadSourceList(Pg, 1120778102));
        Note('Int999', Pg.Int999.Value() + '|' + ReadSourceList(Pg, 1783287656));
        Note('Int1000', Pg.Int1000.Value() + '|' + ReadSourceList(Pg, 1486358600));
        Note('IntMillion', Pg.IntMillion.Value() + '|' + ReadSourceList(Pg, 386614589));
        Note('IntMinus5', Pg.IntMinus5.Value() + '|' + ReadSourceList(Pg, 2031941304));
        Note('IntMinus99', Pg.IntMinus99.Value() + '|' + ReadSourceList(Pg, 44512923));
        Note('IntMinus100', Pg.IntMinus100.Value() + '|' + ReadSourceList(Pg, 1160163092));
        Note('IntMinus999', Pg.IntMinus999.Value() + '|' + ReadSourceList(Pg, 1947758268));
        Note('IntMinus1000', Pg.IntMinus1000.Value() + '|' + ReadSourceList(Pg, 2103640636));
        Note('WideVarText', Pg.WideVarText.Value() + '|' + ReadSourceList(Pg, 1855975573));
        Note('WideVarCode', Pg.WideVarCode.Value() + '|' + ReadSourceList(Pg, 1719268019));
        Note('WideVarInt', Pg.WideVarInt.Value() + '|' + ReadSourceList(Pg, 420960747));
        Note('WideVarDec', Pg.WideVarDec.Value() + '|' + ReadSourceList(Pg, 1039372822));
        Note('WideVarBool', Pg.WideVarBool.Value() + '|' + ReadSourceList(Pg, 544510186));
        Note('WideFlowText', Pg.WideFlowText.Value() + '|' + ReadSourceList(Pg, 1496901918));
        Note('WideInt999', Pg.WideInt999.Value() + '|' + ReadSourceList(Pg, 1746787527));
        Note('WideInt1000', Pg.WideInt1000.Value() + '|' + ReadSourceList(Pg, 2059995103));
        Note('WideIntMinus1000', Pg.WideIntMinus1000.Value() + '|' + ReadSourceList(Pg, 269137709));
        Note('WideLabel', Pg.WideLabel.Value() + '|' + ReadSourceList(Pg, 1938901939));
        Pg.Close();
        Expect('VarText', '0|0');
        Expect('VarCode', '0|0');
        Expect('VarInt', '5|5');
        Expect('VarDec', '1.50|1.50');
        Expect('VarBool', '0|0');
        Expect('VarDay', '0|0');
        Expect('VarBig', '0|0');
        Expect('VarOpt', '1|1');
        Expect('VarAt', '0|0');
        Expect('VarStamp', '0|0');
        Expect('VarGuid', '0|0');
        Expect('VarKind', '1|1');
        Expect('VarSpan', '0|0');
        Expect('LabelText', 'Info|Info');
        Expect('FlowText', '0|0');
        Expect('FlowFlag', '0|0');
        Expect('FlowCount', '1|1');
        Expect('DozenKind', '12|12');
        Expect('TopKind', '999|999');
        Expect('BigKind', '999+|999+');
        Expect('Int12', '12|12');
        Expect('Int999', '999|999');
        Expect('Int1000', '999+|999+');
        Expect('IntMillion', '999+|999+');
        Expect('IntMinus5', '-5|-5');
        Expect('IntMinus99', '-99|-99');
        Expect('IntMinus100', '999+|999+');
        Expect('IntMinus999', '999+|999+');
        Expect('IntMinus1000', '999+|999+');
        Expect('WideVarText', '0|0');
        Expect('WideVarCode', '0|0');
        Expect('WideVarInt', '5|5');
        Expect('WideVarDec', '1.50|1.50');
        Expect('WideVarBool', '0|0');
        Expect('WideFlowText', '0|0');
        Expect('WideInt999', '999|999');
        Expect('WideInt1000', '999+|999+');
        Expect('WideIntMinus1000', '999+|999+');
        Expect('WideLabel', 'Info|Info');
    end;

    [Test]
    procedure CueSourcesList_ExpressionByName()
    var
        Pg: TestPage "LT GFI Cue Source List";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', Pg.ExprText.Value());
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [Test]
    procedure CueSourcesList_ExpressionById()
    var
        Pg: TestPage "LT GFI Cue Source List";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', ReadSourceList(Pg, 1524352840));
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [TryFunction]
    local procedure TrySourceDoc(var Pg: TestPage "LT GFI Cue Source Doc"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadSourceDoc(var Pg: TestPage "LT GFI Cue Source Doc"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySourceDoc(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Each control by its name, then through GetField; the control bound to an expression in tests of its own.
    [Test]
    procedure CueSourcesDocument_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Source Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('VarText', Pg.VarText.Value() + '|' + ReadSourceDoc(Pg, 433645165));
        Note('VarCode', Pg.VarCode.Value() + '|' + ReadSourceDoc(Pg, 216167365));
        Note('VarInt', Pg.VarInt.Value() + '|' + ReadSourceDoc(Pg, 756471219));
        Note('VarDec', Pg.VarDec.Value() + '|' + ReadSourceDoc(Pg, 1826646510));
        Note('VarBool', Pg.VarBool.Value() + '|' + ReadSourceDoc(Pg, 1507121618));
        Note('VarDay', Pg.VarDay.Value() + '|' + ReadSourceDoc(Pg, 1754759908));
        Note('VarBig', Pg.VarBig.Value() + '|' + ReadSourceDoc(Pg, 1023113444));
        Note('VarOpt', Pg.VarOpt.Value() + '|' + ReadSourceDoc(Pg, 81462245));
        Note('VarAt', Pg.VarAt.Value() + '|' + ReadSourceDoc(Pg, 303209827));
        Note('VarStamp', Pg.VarStamp.Value() + '|' + ReadSourceDoc(Pg, 1160875827));
        Note('VarGuid', Pg.VarGuid.Value() + '|' + ReadSourceDoc(Pg, 1326181425));
        Note('VarKind', Pg.VarKind.Value() + '|' + ReadSourceDoc(Pg, 974483384));
        Note('VarSpan', Pg.VarSpan.Value() + '|' + ReadSourceDoc(Pg, 188499532));
        Note('LabelText', Pg.LabelText.Value() + '|' + ReadSourceDoc(Pg, 887135262));
        Note('FlowText', Pg.FlowText.Value() + '|' + ReadSourceDoc(Pg, 775731962));
        Note('FlowFlag', Pg.FlowFlag.Value() + '|' + ReadSourceDoc(Pg, 905257141));
        Note('FlowCount', Pg.FlowCount.Value() + '|' + ReadSourceDoc(Pg, 38801708));
        Note('DozenKind', Pg.DozenKind.Value() + '|' + ReadSourceDoc(Pg, 568774679));
        Note('TopKind', Pg.TopKind.Value() + '|' + ReadSourceDoc(Pg, 1102037990));
        Note('BigKind', Pg.BigKind.Value() + '|' + ReadSourceDoc(Pg, 401779705));
        Note('Int12', Pg.Int12.Value() + '|' + ReadSourceDoc(Pg, 1974364891));
        Note('Int999', Pg.Int999.Value() + '|' + ReadSourceDoc(Pg, 922642721));
        Note('Int1000', Pg.Int1000.Value() + '|' + ReadSourceDoc(Pg, 972896825));
        Note('IntMillion', Pg.IntMillion.Value() + '|' + ReadSourceDoc(Pg, 1109022694));
        Note('IntMinus5', Pg.IntMinus5.Value() + '|' + ReadSourceDoc(Pg, 783050217));
        Note('IntMinus99', Pg.IntMinus99.Value() + '|' + ReadSourceDoc(Pg, 661241758));
        Note('IntMinus100', Pg.IntMinus100.Value() + '|' + ReadSourceDoc(Pg, 189939139));
        Note('IntMinus999', Pg.IntMinus999.Value() + '|' + ReadSourceDoc(Pg, 1929495379));
        Note('IntMinus1000', Pg.IntMinus1000.Value() + '|' + ReadSourceDoc(Pg, 1680291499));
        Note('WideVarText', Pg.WideVarText.Value() + '|' + ReadSourceDoc(Pg, 469280570));
        Note('WideVarCode', Pg.WideVarCode.Value() + '|' + ReadSourceDoc(Pg, 925269746));
        Note('WideVarInt', Pg.WideVarInt.Value() + '|' + ReadSourceDoc(Pg, 489629884));
        Note('WideVarDec', Pg.WideVarDec.Value() + '|' + ReadSourceDoc(Pg, 999817357));
        Note('WideVarBool', Pg.WideVarBool.Value() + '|' + ReadSourceDoc(Pg, 454871929));
        Note('WideFlowText', Pg.WideFlowText.Value() + '|' + ReadSourceDoc(Pg, 1735489563));
        Note('WideInt999', Pg.WideInt999.Value() + '|' + ReadSourceDoc(Pg, 1200164304));
        Note('WideInt1000', Pg.WideInt1000.Value() + '|' + ReadSourceDoc(Pg, 2122915424));
        Note('WideIntMinus1000', Pg.WideIntMinus1000.Value() + '|' + ReadSourceDoc(Pg, 1531228716));
        Note('WideLabel', Pg.WideLabel.Value() + '|' + ReadSourceDoc(Pg, 2077287828));
        Pg.Close();
        Expect('VarText', '0|0');
        Expect('VarCode', '0|0');
        Expect('VarInt', '5|5');
        Expect('VarDec', '1.50|1.50');
        Expect('VarBool', '0|0');
        Expect('VarDay', '0|0');
        Expect('VarBig', '0|0');
        Expect('VarOpt', '1|1');
        Expect('VarAt', '0|0');
        Expect('VarStamp', '0|0');
        Expect('VarGuid', '0|0');
        Expect('VarKind', '1|1');
        Expect('VarSpan', '0|0');
        Expect('LabelText', 'Info|Info');
        Expect('FlowText', '0|0');
        Expect('FlowFlag', '0|0');
        Expect('FlowCount', '1|1');
        Expect('DozenKind', '12|12');
        Expect('TopKind', '999|999');
        Expect('BigKind', '999+|999+');
        Expect('Int12', '12|12');
        Expect('Int999', '999|999');
        Expect('Int1000', '999+|999+');
        Expect('IntMillion', '999+|999+');
        Expect('IntMinus5', '-5|-5');
        Expect('IntMinus99', '-99|-99');
        Expect('IntMinus100', '999+|999+');
        Expect('IntMinus999', '999+|999+');
        Expect('IntMinus1000', '999+|999+');
        Expect('WideVarText', '0|0');
        Expect('WideVarCode', '0|0');
        Expect('WideVarInt', '5|5');
        Expect('WideVarDec', '1.50|1.50');
        Expect('WideVarBool', '0|0');
        Expect('WideFlowText', '0|0');
        Expect('WideInt999', '999|999');
        Expect('WideInt1000', '999+|999+');
        Expect('WideIntMinus1000', '999+|999+');
        Expect('WideLabel', 'Info|Info');
    end;

    [Test]
    procedure CueSourcesDocument_ExpressionByName()
    var
        Pg: TestPage "LT GFI Cue Source Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', Pg.ExprText.Value());
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [Test]
    procedure CueSourcesDocument_ExpressionById()
    var
        Pg: TestPage "LT GFI Cue Source Doc";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', ReadSourceDoc(Pg, 770092369));
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [TryFunction]
    local procedure TrySourceLPart(var Pg: TestPage "LT GFI Cue Source Lines"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadSourceLPart(var Pg: TestPage "LT GFI Cue Source Lines"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySourceLPart(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Each control by its name, then through GetField; the control bound to an expression in tests of its own.
    [Test]
    procedure CueSourcesListPart_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Source Lines";
    begin
        Initialize();
        Pg.OpenView();
        Note('VarText', Pg.VarText.Value() + '|' + ReadSourceLPart(Pg, 955520804));
        Note('VarCode', Pg.VarCode.Value() + '|' + ReadSourceLPart(Pg, 1219862100));
        Note('VarInt', Pg.VarInt.Value() + '|' + ReadSourceLPart(Pg, 1458543850));
        Note('VarDec', Pg.VarDec.Value() + '|' + ReadSourceLPart(Pg, 1029539355));
        Note('VarBool', Pg.VarBool.Value() + '|' + ReadSourceLPart(Pg, 1824218335));
        Note('VarDay', Pg.VarDay.Value() + '|' + ReadSourceLPart(Pg, 1101425957));
        Note('VarBig', Pg.VarBig.Value() + '|' + ReadSourceLPart(Pg, 670291893));
        Note('VarOpt', Pg.VarOpt.Value() + '|' + ReadSourceLPart(Pg, 535906718));
        Note('VarAt', Pg.VarAt.Value() + '|' + ReadSourceLPart(Pg, 479578508));
        Note('VarStamp', Pg.VarStamp.Value() + '|' + ReadSourceLPart(Pg, 648751370));
        Note('VarGuid', Pg.VarGuid.Value() + '|' + ReadSourceLPart(Pg, 1994201538));
        Note('VarKind', Pg.VarKind.Value() + '|' + ReadSourceLPart(Pg, 293964487));
        Note('VarSpan', Pg.VarSpan.Value() + '|' + ReadSourceLPart(Pg, 1099433797));
        Note('LabelText', Pg.LabelText.Value() + '|' + ReadSourceLPart(Pg, 514748513));
        Note('FlowText', Pg.FlowText.Value() + '|' + ReadSourceLPart(Pg, 649351917));
        Note('FlowFlag', Pg.FlowFlag.Value() + '|' + ReadSourceLPart(Pg, 1309246318));
        Note('FlowCount', Pg.FlowCount.Value() + '|' + ReadSourceLPart(Pg, 1859346341));
        Note('DozenKind', Pg.DozenKind.Value() + '|' + ReadSourceLPart(Pg, 1285389830));
        Note('TopKind', Pg.TopKind.Value() + '|' + ReadSourceLPart(Pg, 885985767));
        Note('BigKind', Pg.BigKind.Value() + '|' + ReadSourceLPart(Pg, 1604286072));
        Note('Int12', Pg.Int12.Value() + '|' + ReadSourceLPart(Pg, 1384166516));
        Note('Int999', Pg.Int999.Value() + '|' + ReadSourceLPart(Pg, 1766185926));
        Note('Int1000', Pg.Int1000.Value() + '|' + ReadSourceLPart(Pg, 196387910));
        Note('IntMillion', Pg.IntMillion.Value() + '|' + ReadSourceLPart(Pg, 1975852707));
        Note('IntMinus5', Pg.IntMinus5.Value() + '|' + ReadSourceLPart(Pg, 478316506));
        Note('IntMinus99', Pg.IntMinus99.Value() + '|' + ReadSourceLPart(Pg, 85654187));
        Note('IntMinus100', Pg.IntMinus100.Value() + '|' + ReadSourceLPart(Pg, 1176945790));
        Note('IntMinus999', Pg.IntMinus999.Value() + '|' + ReadSourceLPart(Pg, 1801561630));
        Note('IntMinus1000', Pg.IntMinus1000.Value() + '|' + ReadSourceLPart(Pg, 1544531966));
        Note('WideVarText', Pg.WideVarText.Value() + '|' + ReadSourceLPart(Pg, 2044911099));
        Note('WideVarCode', Pg.WideVarCode.Value() + '|' + ReadSourceLPart(Pg, 1939433651));
        Note('WideVarInt', Pg.WideVarInt.Value() + '|' + ReadSourceLPart(Pg, 43474613));
        Note('WideVarDec', Pg.WideVarDec.Value() + '|' + ReadSourceLPart(Pg, 1461177108));
        Note('WideVarBool', Pg.WideVarBool.Value() + '|' + ReadSourceLPart(Pg, 1453476056));
        Note('WideFlowText', Pg.WideFlowText.Value() + '|' + ReadSourceLPart(Pg, 145605668));
        Note('WideInt999', Pg.WideInt999.Value() + '|' + ReadSourceLPart(Pg, 1707767399));
        Note('WideInt1000', Pg.WideInt1000.Value() + '|' + ReadSourceLPart(Pg, 680396783));
        Note('WideIntMinus1000', Pg.WideIntMinus1000.Value() + '|' + ReadSourceLPart(Pg, 145679981));
        Note('WideLabel', Pg.WideLabel.Value() + '|' + ReadSourceLPart(Pg, 2008062029));
        Pg.Close();
        Expect('VarText', '0|0');
        Expect('VarCode', '0|0');
        Expect('VarInt', '5|5');
        Expect('VarDec', '1.50|1.50');
        Expect('VarBool', '0|0');
        Expect('VarDay', '0|0');
        Expect('VarBig', '0|0');
        Expect('VarOpt', '1|1');
        Expect('VarAt', '0|0');
        Expect('VarStamp', '0|0');
        Expect('VarGuid', '0|0');
        Expect('VarKind', '1|1');
        Expect('VarSpan', '0|0');
        Expect('LabelText', 'Info|Info');
        Expect('FlowText', '0|0');
        Expect('FlowFlag', '0|0');
        Expect('FlowCount', '1|1');
        Expect('DozenKind', '12|12');
        Expect('TopKind', '999|999');
        Expect('BigKind', '999+|999+');
        Expect('Int12', '12|12');
        Expect('Int999', '999|999');
        Expect('Int1000', '999+|999+');
        Expect('IntMillion', '999+|999+');
        Expect('IntMinus5', '-5|-5');
        Expect('IntMinus99', '-99|-99');
        Expect('IntMinus100', '999+|999+');
        Expect('IntMinus999', '999+|999+');
        Expect('IntMinus1000', '999+|999+');
        Expect('WideVarText', '0|0');
        Expect('WideVarCode', '0|0');
        Expect('WideVarInt', '5|5');
        Expect('WideVarDec', '1.50|1.50');
        Expect('WideVarBool', '0|0');
        Expect('WideFlowText', '0|0');
        Expect('WideInt999', '999|999');
        Expect('WideInt1000', '999+|999+');
        Expect('WideIntMinus1000', '999+|999+');
        Expect('WideLabel', 'Info|Info');
    end;

    [Test]
    procedure CueSourcesListPart_ExpressionByName()
    var
        Pg: TestPage "LT GFI Cue Source Lines";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', Pg.ExprText.Value());
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [Test]
    procedure CueSourcesListPart_ExpressionById()
    var
        Pg: TestPage "LT GFI Cue Source Lines";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', ReadSourceLPart(Pg, 1605672858));
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [TryFunction]
    local procedure TrySourceHost(var Pg: TestPage "LT GFI Cue Source Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Lines.GetField(Id).Value();
    end;

    local procedure ReadSourceHost(var Pg: TestPage "LT GFI Cue Source Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySourceHost(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Each control by its name, then through GetField; the control bound to an expression in tests of its own.
    [Test]
    procedure CueSourcesCardPartOfCard_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Source Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('VarText', Pg.Lines.VarText.Value() + '|' + ReadSourceHost(Pg, 1527468952));
        Note('VarCode', Pg.Lines.VarCode.Value() + '|' + ReadSourceHost(Pg, 254905472));
        Note('VarInt', Pg.Lines.VarInt.Value() + '|' + ReadSourceHost(Pg, 860524190));
        Note('VarDec', Pg.Lines.VarDec.Value() + '|' + ReadSourceHost(Pg, 369476817));
        Note('VarBool', Pg.Lines.VarBool.Value() + '|' + ReadSourceHost(Pg, 1962634677));
        Note('VarDay', Pg.Lines.VarDay.Value() + '|' + ReadSourceHost(Pg, 1378938607));
        Note('VarBig', Pg.Lines.VarBig.Value() + '|' + ReadSourceHost(Pg, 459590655));
        Note('VarOpt', Pg.Lines.VarOpt.Value() + '|' + ReadSourceHost(Pg, 144579146));
        Note('VarAt', Pg.Lines.VarAt.Value() + '|' + ReadSourceHost(Pg, 929211672));
        Note('VarStamp', Pg.Lines.VarStamp.Value() + '|' + ReadSourceHost(Pg, 1830917502));
        Note('VarGuid', Pg.Lines.VarGuid.Value() + '|' + ReadSourceHost(Pg, 732461898));
        Note('VarKind', Pg.Lines.VarKind.Value() + '|' + ReadSourceHost(Pg, 377434157));
        Note('VarSpan', Pg.Lines.VarSpan.Value() + '|' + ReadSourceHost(Pg, 859333711));
        Note('LabelText', Pg.Lines.LabelText.Value() + '|' + ReadSourceHost(Pg, 79556885));
        Note('FlowText', Pg.Lines.FlowText.Value() + '|' + ReadSourceHost(Pg, 24117863));
        Note('FlowFlag', Pg.Lines.FlowFlag.Value() + '|' + ReadSourceHost(Pg, 1678809786));
        Note('FlowCount', Pg.Lines.FlowCount.Value() + '|' + ReadSourceHost(Pg, 44268943));
        Note('DozenKind', Pg.Lines.DozenKind.Value() + '|' + ReadSourceHost(Pg, 1705763730));
        Note('TopKind', Pg.Lines.TopKind.Value() + '|' + ReadSourceHost(Pg, 1457469907));
        Note('BigKind', Pg.Lines.BigKind.Value() + '|' + ReadSourceHost(Pg, 495854204));
        Note('Int12', Pg.Lines.Int12.Value() + '|' + ReadSourceHost(Pg, 218397760));
        Note('Int999', Pg.Lines.Int999.Value() + '|' + ReadSourceHost(Pg, 841828014));
        Note('Int1000', Pg.Lines.Int1000.Value() + '|' + ReadSourceHost(Pg, 769191314));
        Note('IntMillion', Pg.Lines.IntMillion.Value() + '|' + ReadSourceHost(Pg, 842297257));
        Note('IntMinus5', Pg.Lines.IntMinus5.Value() + '|' + ReadSourceHost(Pg, 1206528878));
        Note('IntMinus99', Pg.Lines.IntMinus99.Value() + '|' + ReadSourceHost(Pg, 722441185));
        Note('IntMinus100', Pg.Lines.IntMinus100.Value() + '|' + ReadSourceHost(Pg, 1972362058));
        Note('IntMinus999', Pg.Lines.IntMinus999.Value() + '|' + ReadSourceHost(Pg, 1718777750));
        Note('IntMinus1000', Pg.Lines.IntMinus1000.Value() + '|' + ReadSourceHost(Pg, 1718802166));
        Note('WideVarText', Pg.Lines.WideVarText.Value() + '|' + ReadSourceHost(Pg, 1853054289));
        Note('WideVarCode', Pg.Lines.WideVarCode.Value() + '|' + ReadSourceHost(Pg, 896896953));
        Note('WideVarInt', Pg.Lines.WideVarInt.Value() + '|' + ReadSourceHost(Pg, 1404772865));
        Note('WideVarDec', Pg.Lines.WideVarDec.Value() + '|' + ReadSourceHost(Pg, 506701120));
        Note('WideVarBool', Pg.Lines.WideVarBool.Value() + '|' + ReadSourceHost(Pg, 836693268));
        Note('WideFlowText', Pg.Lines.WideFlowText.Value() + '|' + ReadSourceHost(Pg, 1730067128));
        Note('WideInt999', Pg.Lines.WideInt999.Value() + '|' + ReadSourceHost(Pg, 1218472653));
        Note('WideInt1000', Pg.Lines.WideInt1000.Value() + '|' + ReadSourceHost(Pg, 1957532795));
        Note('WideIntMinus1000', Pg.Lines.WideIntMinus1000.Value() + '|' + ReadSourceHost(Pg, 287020281));
        Note('WideLabel', Pg.Lines.WideLabel.Value() + '|' + ReadSourceHost(Pg, 1370312409));
        Pg.Close();
        Expect('VarText', '0|0');
        Expect('VarCode', '0|0');
        Expect('VarInt', '5|5');
        Expect('VarDec', '1.50|1.50');
        Expect('VarBool', '0|0');
        Expect('VarDay', '0|0');
        Expect('VarBig', '0|0');
        Expect('VarOpt', '1|1');
        Expect('VarAt', '0|0');
        Expect('VarStamp', '0|0');
        Expect('VarGuid', '0|0');
        Expect('VarKind', '1|1');
        Expect('VarSpan', '0|0');
        Expect('LabelText', 'Info|Info');
        Expect('FlowText', '0|0');
        Expect('FlowFlag', '0|0');
        Expect('FlowCount', '1|1');
        Expect('DozenKind', '12|12');
        Expect('TopKind', '999|999');
        Expect('BigKind', '999+|999+');
        Expect('Int12', '12|12');
        Expect('Int999', '999|999');
        Expect('Int1000', '999+|999+');
        Expect('IntMillion', '999+|999+');
        Expect('IntMinus5', '-5|-5');
        Expect('IntMinus99', '-99|-99');
        Expect('IntMinus100', '999+|999+');
        Expect('IntMinus999', '999+|999+');
        Expect('IntMinus1000', '999+|999+');
        Expect('WideVarText', '0|0');
        Expect('WideVarCode', '0|0');
        Expect('WideVarInt', '5|5');
        Expect('WideVarDec', '1.50|1.50');
        Expect('WideVarBool', '0|0');
        Expect('WideFlowText', '0|0');
        Expect('WideInt999', '999|999');
        Expect('WideInt1000', '999+|999+');
        Expect('WideIntMinus1000', '999+|999+');
        Expect('WideLabel', 'Info|Info');
    end;

    [Test]
    procedure CueSourcesCardPartOfCard_ExpressionByName()
    var
        Pg: TestPage "LT GFI Cue Source Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', Pg.Lines.ExprText.Value());
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [Test]
    procedure CueSourcesCardPartOfCard_ExpressionById()
    var
        Pg: TestPage "LT GFI Cue Source Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', ReadSourceHost(Pg, 2024441486));
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [TryFunction]
    local procedure TrySourceSheet(var Pg: TestPage "LT GFI Cue Source Sheet"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.GetField(Id).Value();
    end;

    local procedure ReadSourceSheet(var Pg: TestPage "LT GFI Cue Source Sheet"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySourceSheet(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Each control by its name, then through GetField; the control bound to an expression in tests of its own.
    [Test]
    procedure CueSourcesWorksheet_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Source Sheet";
    begin
        Initialize();
        Pg.OpenView();
        Note('VarText', Pg.VarText.Value() + '|' + ReadSourceSheet(Pg, 17154226));
        Note('VarCode', Pg.VarCode.Value() + '|' + ReadSourceSheet(Pg, 1747987354));
        Note('VarInt', Pg.VarInt.Value() + '|' + ReadSourceSheet(Pg, 1117112792));
        Note('VarDec', Pg.VarDec.Value() + '|' + ReadSourceSheet(Pg, 1200687655));
        Note('VarBool', Pg.VarBool.Value() + '|' + ReadSourceSheet(Pg, 464865581));
        Note('VarDay', Pg.VarDay.Value() + '|' + ReadSourceSheet(Pg, 1804437145));
        Note('VarBig', Pg.VarBig.Value() + '|' + ReadSourceSheet(Pg, 1064178153));
        Note('VarOpt', Pg.VarOpt.Value() + '|' + ReadSourceSheet(Pg, 542348800));
        Note('VarAt', Pg.VarAt.Value() + '|' + ReadSourceSheet(Pg, 357226398));
        Note('VarStamp', Pg.VarStamp.Value() + '|' + ReadSourceSheet(Pg, 1519527128));
        Note('VarGuid', Pg.VarGuid.Value() + '|' + ReadSourceSheet(Pg, 441972756));
        Note('VarKind', Pg.VarKind.Value() + '|' + ReadSourceSheet(Pg, 1834412715));
        Note('VarSpan', Pg.VarSpan.Value() + '|' + ReadSourceSheet(Pg, 1463165559));
        Note('LabelText', Pg.LabelText.Value() + '|' + ReadSourceSheet(Pg, 611923981));
        Note('FlowText', Pg.FlowText.Value() + '|' + ReadSourceSheet(Pg, 945192945));
        Note('FlowFlag', Pg.FlowFlag.Value() + '|' + ReadSourceSheet(Pg, 414160624));
        Note('FlowCount', Pg.FlowCount.Value() + '|' + ReadSourceSheet(Pg, 1150386825));
        Note('DozenKind', Pg.DozenKind.Value() + '|' + ReadSourceSheet(Pg, 1307479020));
        Note('TopKind', Pg.TopKind.Value() + '|' + ReadSourceSheet(Pg, 999460309));
        Note('BigKind', Pg.BigKind.Value() + '|' + ReadSourceSheet(Pg, 983169350));
        Note('Int12', Pg.Int12.Value() + '|' + ReadSourceSheet(Pg, 540369402));
        Note('Int999', Pg.Int999.Value() + '|' + ReadSourceSheet(Pg, 1800893052));
        Note('Int1000', Pg.Int1000.Value() + '|' + ReadSourceSheet(Pg, 1631620788));
        Note('IntMillion', Pg.IntMillion.Value() + '|' + ReadSourceSheet(Pg, 365637503));
        Note('IntMinus5', Pg.IntMinus5.Value() + '|' + ReadSourceSheet(Pg, 122572524));
        Note('IntMinus99', Pg.IntMinus99.Value() + '|' + ReadSourceSheet(Pg, 529914089));
        Note('IntMinus100', Pg.IntMinus100.Value() + '|' + ReadSourceSheet(Pg, 346287856));
        Note('IntMinus999', Pg.IntMinus999.Value() + '|' + ReadSourceSheet(Pg, 278327984));
        Note('IntMinus1000', Pg.IntMinus1000.Value() + '|' + ReadSourceSheet(Pg, 192648000));
        Note('WideVarText', Pg.WideVarText.Value() + '|' + ReadSourceSheet(Pg, 525052151));
        Note('WideVarCode', Pg.WideVarCode.Value() + '|' + ReadSourceSheet(Pg, 771333151));
        Note('WideVarInt', Pg.WideVarInt.Value() + '|' + ReadSourceSheet(Pg, 1164519927));
        Note('WideVarDec', Pg.WideVarDec.Value() + '|' + ReadSourceSheet(Pg, 2058174506));
        Note('WideVarBool', Pg.WideVarBool.Value() + '|' + ReadSourceSheet(Pg, 1800345162));
        Note('WideFlowText', Pg.WideFlowText.Value() + '|' + ReadSourceSheet(Pg, 79878078));
        Note('WideInt999', Pg.WideInt999.Value() + '|' + ReadSourceSheet(Pg, 1872710821));
        Note('WideInt1000', Pg.WideInt1000.Value() + '|' + ReadSourceSheet(Pg, 2138010461));
        Note('WideIntMinus1000', Pg.WideIntMinus1000.Value() + '|' + ReadSourceSheet(Pg, 2061756271));
        Note('WideLabel', Pg.WideLabel.Value() + '|' + ReadSourceSheet(Pg, 1857168481));
        Pg.Close();
        Expect('VarText', '0|0');
        Expect('VarCode', '0|0');
        Expect('VarInt', '5|5');
        Expect('VarDec', '1.50|1.50');
        Expect('VarBool', '0|0');
        Expect('VarDay', '0|0');
        Expect('VarBig', '0|0');
        Expect('VarOpt', '1|1');
        Expect('VarAt', '0|0');
        Expect('VarStamp', '0|0');
        Expect('VarGuid', '0|0');
        Expect('VarKind', '1|1');
        Expect('VarSpan', '0|0');
        Expect('LabelText', 'Info|Info');
        Expect('FlowText', '0|0');
        Expect('FlowFlag', '0|0');
        Expect('FlowCount', '1|1');
        Expect('DozenKind', '12|12');
        Expect('TopKind', '999|999');
        Expect('BigKind', '999+|999+');
        Expect('Int12', '12|12');
        Expect('Int999', '999|999');
        Expect('Int1000', '999+|999+');
        Expect('IntMillion', '999+|999+');
        Expect('IntMinus5', '-5|-5');
        Expect('IntMinus99', '-99|-99');
        Expect('IntMinus100', '999+|999+');
        Expect('IntMinus999', '999+|999+');
        Expect('IntMinus1000', '999+|999+');
        Expect('WideVarText', '0|0');
        Expect('WideVarCode', '0|0');
        Expect('WideVarInt', '5|5');
        Expect('WideVarDec', '1.50|1.50');
        Expect('WideVarBool', '0|0');
        Expect('WideFlowText', '0|0');
        Expect('WideInt999', '999|999');
        Expect('WideInt1000', '999+|999+');
        Expect('WideIntMinus1000', '999+|999+');
        Expect('WideLabel', 'Info|Info');
    end;

    [Test]
    procedure CueSourcesWorksheet_ExpressionByName()
    var
        Pg: TestPage "LT GFI Cue Source Sheet";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', Pg.ExprText.Value());
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [Test]
    procedure CueSourcesWorksheet_ExpressionById()
    var
        Pg: TestPage "LT GFI Cue Source Sheet";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', ReadSourceSheet(Pg, 286433572));
        Pg.Close();
        Expect('ExprText', '0');
    end;

    // The Integers by their names alone: the runner refuses the other types there.
    [Test]
    procedure CueSourcesWorksheet_IntegersByName()
    var
        Pg: TestPage "LT GFI Cue Source Sheet";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int12', Pg.Int12.Value());
        Note('Int999', Pg.Int999.Value());
        Note('Int1000', Pg.Int1000.Value());
        Note('IntMillion', Pg.IntMillion.Value());
        Note('IntMinus5', Pg.IntMinus5.Value());
        Note('IntMinus99', Pg.IntMinus99.Value());
        Note('IntMinus100', Pg.IntMinus100.Value());
        Note('IntMinus999', Pg.IntMinus999.Value());
        Note('IntMinus1000', Pg.IntMinus1000.Value());
        Pg.Close();
        Expect('Int12', '12');
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMillion', '999+');
        Expect('IntMinus5', '-5');
        Expect('IntMinus99', '-99');
        Expect('IntMinus100', '999+');
        Expect('IntMinus999', '999+');
        Expect('IntMinus1000', '999+');
    end;

    [TryFunction]
    local procedure TrySourceLHost(var Pg: TestPage "LT GFI Cue Source Host"; Id: Integer; var Shown: Text)
    begin
        Shown := Pg.Rows.GetField(Id).Value();
    end;

    local procedure ReadSourceLHost(var Pg: TestPage "LT GFI Cue Source Host"; Id: Integer): Text
    var
        Shown: Text;
    begin
        ClearLastError();
        if TrySourceLHost(Pg, Id, Shown) then
            exit(Shown);
        exit(Failure());
    end;

    // Each control by its name, then through GetField; the control bound to an expression in tests of its own.
    [Test]
    procedure CueSourcesListPartOfCard_ValueByNameAndById()
    var
        Pg: TestPage "LT GFI Cue Source Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('VarText', Pg.Rows.VarText.Value() + '|' + ReadSourceLHost(Pg, 955520804));
        Note('VarCode', Pg.Rows.VarCode.Value() + '|' + ReadSourceLHost(Pg, 1219862100));
        Note('VarInt', Pg.Rows.VarInt.Value() + '|' + ReadSourceLHost(Pg, 1458543850));
        Note('VarDec', Pg.Rows.VarDec.Value() + '|' + ReadSourceLHost(Pg, 1029539355));
        Note('VarBool', Pg.Rows.VarBool.Value() + '|' + ReadSourceLHost(Pg, 1824218335));
        Note('VarDay', Pg.Rows.VarDay.Value() + '|' + ReadSourceLHost(Pg, 1101425957));
        Note('VarBig', Pg.Rows.VarBig.Value() + '|' + ReadSourceLHost(Pg, 670291893));
        Note('VarOpt', Pg.Rows.VarOpt.Value() + '|' + ReadSourceLHost(Pg, 535906718));
        Note('VarAt', Pg.Rows.VarAt.Value() + '|' + ReadSourceLHost(Pg, 479578508));
        Note('VarStamp', Pg.Rows.VarStamp.Value() + '|' + ReadSourceLHost(Pg, 648751370));
        Note('VarGuid', Pg.Rows.VarGuid.Value() + '|' + ReadSourceLHost(Pg, 1994201538));
        Note('VarKind', Pg.Rows.VarKind.Value() + '|' + ReadSourceLHost(Pg, 293964487));
        Note('VarSpan', Pg.Rows.VarSpan.Value() + '|' + ReadSourceLHost(Pg, 1099433797));
        Note('LabelText', Pg.Rows.LabelText.Value() + '|' + ReadSourceLHost(Pg, 514748513));
        Note('FlowText', Pg.Rows.FlowText.Value() + '|' + ReadSourceLHost(Pg, 649351917));
        Note('FlowFlag', Pg.Rows.FlowFlag.Value() + '|' + ReadSourceLHost(Pg, 1309246318));
        Note('FlowCount', Pg.Rows.FlowCount.Value() + '|' + ReadSourceLHost(Pg, 1859346341));
        Note('DozenKind', Pg.Rows.DozenKind.Value() + '|' + ReadSourceLHost(Pg, 1285389830));
        Note('TopKind', Pg.Rows.TopKind.Value() + '|' + ReadSourceLHost(Pg, 885985767));
        Note('BigKind', Pg.Rows.BigKind.Value() + '|' + ReadSourceLHost(Pg, 1604286072));
        Note('Int12', Pg.Rows.Int12.Value() + '|' + ReadSourceLHost(Pg, 1384166516));
        Note('Int999', Pg.Rows.Int999.Value() + '|' + ReadSourceLHost(Pg, 1766185926));
        Note('Int1000', Pg.Rows.Int1000.Value() + '|' + ReadSourceLHost(Pg, 196387910));
        Note('IntMillion', Pg.Rows.IntMillion.Value() + '|' + ReadSourceLHost(Pg, 1975852707));
        Note('IntMinus5', Pg.Rows.IntMinus5.Value() + '|' + ReadSourceLHost(Pg, 478316506));
        Note('IntMinus99', Pg.Rows.IntMinus99.Value() + '|' + ReadSourceLHost(Pg, 85654187));
        Note('IntMinus100', Pg.Rows.IntMinus100.Value() + '|' + ReadSourceLHost(Pg, 1176945790));
        Note('IntMinus999', Pg.Rows.IntMinus999.Value() + '|' + ReadSourceLHost(Pg, 1801561630));
        Note('IntMinus1000', Pg.Rows.IntMinus1000.Value() + '|' + ReadSourceLHost(Pg, 1544531966));
        Note('WideVarText', Pg.Rows.WideVarText.Value() + '|' + ReadSourceLHost(Pg, 2044911099));
        Note('WideVarCode', Pg.Rows.WideVarCode.Value() + '|' + ReadSourceLHost(Pg, 1939433651));
        Note('WideVarInt', Pg.Rows.WideVarInt.Value() + '|' + ReadSourceLHost(Pg, 43474613));
        Note('WideVarDec', Pg.Rows.WideVarDec.Value() + '|' + ReadSourceLHost(Pg, 1461177108));
        Note('WideVarBool', Pg.Rows.WideVarBool.Value() + '|' + ReadSourceLHost(Pg, 1453476056));
        Note('WideFlowText', Pg.Rows.WideFlowText.Value() + '|' + ReadSourceLHost(Pg, 145605668));
        Note('WideInt999', Pg.Rows.WideInt999.Value() + '|' + ReadSourceLHost(Pg, 1707767399));
        Note('WideInt1000', Pg.Rows.WideInt1000.Value() + '|' + ReadSourceLHost(Pg, 680396783));
        Note('WideIntMinus1000', Pg.Rows.WideIntMinus1000.Value() + '|' + ReadSourceLHost(Pg, 145679981));
        Note('WideLabel', Pg.Rows.WideLabel.Value() + '|' + ReadSourceLHost(Pg, 2008062029));
        Pg.Close();
        Expect('VarText', '0|0');
        Expect('VarCode', '0|0');
        Expect('VarInt', '5|5');
        Expect('VarDec', '1.50|1.50');
        Expect('VarBool', '0|0');
        Expect('VarDay', '0|0');
        Expect('VarBig', '0|0');
        Expect('VarOpt', '1|1');
        Expect('VarAt', '0|0');
        Expect('VarStamp', '0|0');
        Expect('VarGuid', '0|0');
        Expect('VarKind', '1|1');
        Expect('VarSpan', '0|0');
        Expect('LabelText', 'Info|Info');
        Expect('FlowText', '0|0');
        Expect('FlowFlag', '0|0');
        Expect('FlowCount', '1|1');
        Expect('DozenKind', '12|12');
        Expect('TopKind', '999|999');
        Expect('BigKind', '999+|999+');
        Expect('Int12', '12|12');
        Expect('Int999', '999|999');
        Expect('Int1000', '999+|999+');
        Expect('IntMillion', '999+|999+');
        Expect('IntMinus5', '-5|-5');
        Expect('IntMinus99', '-99|-99');
        Expect('IntMinus100', '999+|999+');
        Expect('IntMinus999', '999+|999+');
        Expect('IntMinus1000', '999+|999+');
        Expect('WideVarText', '0|0');
        Expect('WideVarCode', '0|0');
        Expect('WideVarInt', '5|5');
        Expect('WideVarDec', '1.50|1.50');
        Expect('WideVarBool', '0|0');
        Expect('WideFlowText', '0|0');
        Expect('WideInt999', '999|999');
        Expect('WideInt1000', '999+|999+');
        Expect('WideIntMinus1000', '999+|999+');
        Expect('WideLabel', 'Info|Info');
    end;

    [Test]
    procedure CueSourcesListPartOfCard_ExpressionByName()
    var
        Pg: TestPage "LT GFI Cue Source Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', Pg.Rows.ExprText.Value());
        Pg.Close();
        Expect('ExprText', '0');
    end;

    [Test]
    procedure CueSourcesListPartOfCard_ExpressionById()
    var
        Pg: TestPage "LT GFI Cue Source Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('ExprText', ReadSourceLHost(Pg, 1605672858));
        Pg.Close();
        Expect('ExprText', '0');
    end;

    // The Integers by their names alone: the runner refuses the other types there.
    [Test]
    procedure CueSourcesListPartOfCard_IntegersByName()
    var
        Pg: TestPage "LT GFI Cue Source Host";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int12', Pg.Rows.Int12.Value());
        Note('Int999', Pg.Rows.Int999.Value());
        Note('Int1000', Pg.Rows.Int1000.Value());
        Note('IntMillion', Pg.Rows.IntMillion.Value());
        Note('IntMinus5', Pg.Rows.IntMinus5.Value());
        Note('IntMinus99', Pg.Rows.IntMinus99.Value());
        Note('IntMinus100', Pg.Rows.IntMinus100.Value());
        Note('IntMinus999', Pg.Rows.IntMinus999.Value());
        Note('IntMinus1000', Pg.Rows.IntMinus1000.Value());
        Pg.Close();
        Expect('Int12', '12');
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMillion', '999+');
        Expect('IntMinus5', '-5');
        Expect('IntMinus99', '-99');
        Expect('IntMinus100', '999+');
        Expect('IntMinus999', '999+');
        Expect('IntMinus1000', '999+');
    end;

    // An Integer in a cuegroup in the other places, by its name.
    [Test]
    procedure CueInteger_OnListPlus()
    var
        Pg: TestPage "LT GFI On ListPlus";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.Int999.Value());
        Note('Int1000', Pg.Int1000.Value());
        Note('IntMinus100', Pg.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_OnNavigatePage()
    var
        Pg: TestPage "LT GFI On NavigatePage";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.Int999.Value());
        Note('Int1000', Pg.Int1000.Value());
        Note('IntMinus100', Pg.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_OnStandardDialog()
    var
        Pg: TestPage "LT GFI On StandardDialog";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.Int999.Value());
        Note('Int1000', Pg.Int1000.Value());
        Note('IntMinus100', Pg.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_OnConfirmationDialog()
    var
        Pg: TestPage "LT GFI On ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.Int999.Value());
        Note('Int1000', Pg.Int1000.Value());
        Note('IntMinus100', Pg.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_OnNoPageType()
    var
        Pg: TestPage "LT GFI On NoPageType";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.Int999.Value());
        Note('Int1000', Pg.Int1000.Value());
        Note('IntMinus100', Pg.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InCardPartOfDocument()
    var
        Pg: TestPage "LT GFI In Document";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.CardLines.Int999.Value());
        Note('Int1000', Pg.CardLines.Int1000.Value());
        Note('IntMinus100', Pg.CardLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InListPartOfDocument()
    var
        Pg: TestPage "LT GFI In Document";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.ListLines.Int999.Value());
        Note('Int1000', Pg.ListLines.Int1000.Value());
        Note('IntMinus100', Pg.ListLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InCardPartOfList()
    var
        Pg: TestPage "LT GFI In List";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.CardLines.Int999.Value());
        Note('Int1000', Pg.CardLines.Int1000.Value());
        Note('IntMinus100', Pg.CardLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InListPartOfList()
    var
        Pg: TestPage "LT GFI In List";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.ListLines.Int999.Value());
        Note('Int1000', Pg.ListLines.Int1000.Value());
        Note('IntMinus100', Pg.ListLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InCardPartOfListPlus()
    var
        Pg: TestPage "LT GFI In ListPlus";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.CardLines.Int999.Value());
        Note('Int1000', Pg.CardLines.Int1000.Value());
        Note('IntMinus100', Pg.CardLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InListPartOfListPlus()
    var
        Pg: TestPage "LT GFI In ListPlus";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.ListLines.Int999.Value());
        Note('Int1000', Pg.ListLines.Int1000.Value());
        Note('IntMinus100', Pg.ListLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InCardPartOfWorksheet()
    var
        Pg: TestPage "LT GFI In Worksheet";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.CardLines.Int999.Value());
        Note('Int1000', Pg.CardLines.Int1000.Value());
        Note('IntMinus100', Pg.CardLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InListPartOfWorksheet()
    var
        Pg: TestPage "LT GFI In Worksheet";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.ListLines.Int999.Value());
        Note('Int1000', Pg.ListLines.Int1000.Value());
        Note('IntMinus100', Pg.ListLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InCardPartOfNavigatePage()
    var
        Pg: TestPage "LT GFI In NavigatePage";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.CardLines.Int999.Value());
        Note('Int1000', Pg.CardLines.Int1000.Value());
        Note('IntMinus100', Pg.CardLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    [Test]
    procedure CueInteger_InListPartOfNavigatePage()
    var
        Pg: TestPage "LT GFI In NavigatePage";
    begin
        Initialize();
        Pg.OpenView();
        Note('Int999', Pg.ListLines.Int999.Value());
        Note('Int1000', Pg.ListLines.Int1000.Value());
        Note('IntMinus100', Pg.ListLines.IntMinus100.Value());
        Pg.Close();
        Expect('Int999', '999');
        Expect('Int1000', '999+');
        Expect('IntMinus100', '999+');
    end;

    // The typed reads and AssertEquals on the controls of the Card, by their names.
    [TryFunction]
    local procedure TryCueCall0(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.Int12.AsInteger(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall1(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.Int1000.AsInteger(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall2(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.IntMinus100.AsInteger(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall3(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.Int1000.AsDecimal(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall4(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.VarDec.AsDecimal(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall5(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.VarBool.AsBoolean(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall6(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.VarDay.AsDate(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall7(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.VarText.AsInteger(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall8(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Shown := Format(Pg.VarBig.AsInteger(), 0, 9);
    end;

    [TryFunction]
    local procedure TryCueCall9(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.Int12.AssertEquals(12);
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall10(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.Int1000.AssertEquals(1000);
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall11(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.Int1000.AssertEquals('999+');
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall12(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarText.AssertEquals('Alpha');
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall13(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarText.AssertEquals('0');
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall14(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarCode.AssertEquals('R1');
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall15(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarBool.AssertEquals(true);
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall16(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarBool.AssertEquals(false);
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall17(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarDay.AssertEquals(DMY2Date(3, 3, 2026));
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall18(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarKind.AssertEquals('Beta');
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall19(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarKind.AssertEquals(1);
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall20(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarOpt.AssertEquals(1);
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall21(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarBig.AssertEquals(77);
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall22(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.VarBig.AssertEquals(0);
        Shown := 'equal';
    end;

    [TryFunction]
    local procedure TryCueCall23(var Pg: TestPage "LT GFI Cue Source"; var Shown: Text)
    begin
        Pg.LabelText.AssertEquals('Info');
        Shown := 'equal';
    end;

    [Test]
    procedure CueSourcesCard_Int12_AsInteger()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall0(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', '12');
    end;

    [Test]
    procedure CueSourcesCard_Int1000_AsInteger()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall1(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', '1000');
    end;

    [Test]
    procedure CueSourcesCard_IntMinus100_AsInteger()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall2(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', '-100');
    end;

    [Test]
    procedure CueSourcesCard_Int1000_AsDecimal()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall3(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', '1000');
    end;

    [Test]
    procedure CueSourcesCard_VarDec_AsDecimal()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall4(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', '1.5');
    end;

    [Test]
    procedure CueSourcesCard_VarBool_AsBoolean()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall5(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.');
    end;

    [Test]
    procedure CueSourcesCard_VarDay_AsDate()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall6(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', '');
    end;

    [Test]
    procedure CueSourcesCard_VarText_AsInteger()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall7(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', '0');
    end;

    [Test]
    procedure CueSourcesCard_VarBig_AsInteger()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall8(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', '0');
    end;

    [Test]
    procedure CueSourcesCard_Int12_AssertEquals_12()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall9(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'equal');
    end;

    [Test]
    procedure CueSourcesCard_Int1000_AssertEquals_1000()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall10(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'error TestAssertEquals: AssertEquals for Field: Int1000 Expected = ''1000'', Actual = ''999+''');
    end;

    [Test]
    procedure CueSourcesCard_Int1000_AssertEquals_999PlusAsText()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall11(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'equal');
    end;

    [Test]
    procedure CueSourcesCard_VarText_AssertEquals_AlphaAsText()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall12(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'error TestAssertEquals: AssertEquals for Field: VarText Expected = ''Alpha'', Actual = ''0''');
    end;

    [Test]
    procedure CueSourcesCard_VarText_AssertEquals_0AsText()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall13(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'equal');
    end;

    [Test]
    procedure CueSourcesCard_VarCode_AssertEquals_R1AsText()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall14(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'error TestAssertEquals: AssertEquals for Field: VarCode Expected = ''R1'', Actual = ''0''');
    end;

    [Test]
    procedure CueSourcesCard_VarKind_AssertEquals_BetaAsText()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall18(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'error TestAssertEquals: AssertEquals for Field: VarKind Expected = ''Beta'', Actual = ''1''');
    end;

    [Test]
    procedure CueSourcesCard_VarKind_AssertEquals_1()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall19(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'equal');
    end;

    [Test]
    procedure CueSourcesCard_VarOpt_AssertEquals_1()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall20(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'equal');
    end;

    [Test]
    procedure CueSourcesCard_LabelText_AssertEquals_InfoAsText()
    var
        Pg: TestPage "LT GFI Cue Source";
        Shown: Text;
    begin
        Initialize();
        Pg.OpenView();
        ClearLastError();
        if TryCueCall23(Pg, Shown) then
            Note('call', Shown)
        else
            Note('call', Failure());
        Pg.Close();
        Expect('call', 'equal');
    end;
}
