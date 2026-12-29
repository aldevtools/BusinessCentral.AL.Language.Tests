// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 69354, pages 69354-69361, test codeunit 69354; the "LT RqBlank" enums of EnumBlankRequestPage.al
// Probe: al-runner issue 12520. A text of spaces typed into an Enum control bound to a page variable, where one member has the
// caption ' ', on a page without a source table, on a list and on a card without a row. Measured on BC 27.5, 28.5 and 29.0 with the same values.
// Result: one, two and ten spaces select the blank member: the control shows ' ', OnValidate runs and reads the member's
//   ordinal. The member may stand first or later, have ordinal 0, 1, 2 or 1000 and a blank or another name. The page may be a
//   card, list, StandardDialog (also run modally), CardPart or ListPart without a source table, a list with 0, 1 or 2 rows (also
//   from a repeater column) or a card whose source table is empty.
// Not asserted here: OpenNew (on a card without a source table BC refused the open itself with a permission error in the
//   observe run), the empty text, a text in a
//   Variant, a control of a page extension.
// BC versions: 27, 28, 29

table 69354 "LT PvBlank Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 69354 "LT PvBlank Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Choices)
            {
                field(Ext; ExtVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                    end;
                }
                field(Mid; MidVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Mid=' + Format(MidVar.AsInteger()) + ';';
                    end;
                }
                field(Two; TwoVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Two=' + Format(TwoVar.AsInteger()) + ';';
                    end;
                }
                field(Large; LargeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                    end;
                }
                field(Named; NamedVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Named=' + Format(NamedVar.AsInteger()) + ';';
                    end;
                }
                field(Seen; Seen) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
        MidVar: Enum "LT RqBlank Mid";
        TwoVar: Enum "LT RqBlank Two";
        LargeVar: Enum "LT RqBlank Large";
        NamedVar: Enum "LT RqBlank Named";
        Seen: Text;
}

page 69355 "LT PvBlank List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Choices)
            {
                field(Ext; ExtVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                    end;
                }
                field(Large; LargeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                    end;
                }
                field(Seen; Seen) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
        LargeVar: Enum "LT RqBlank Large";
        Seen: Text;
}

page 69356 "LT PvBlank Row List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PvBlank Row";

    layout
    {
        area(Content)
        {
            group(Choices)
            {
                field(Ext; ExtVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                    end;
                }
                field(Mid; MidVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Mid=' + Format(MidVar.AsInteger()) + ';';
                    end;
                }
                field(Two; TwoVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Two=' + Format(TwoVar.AsInteger()) + ';';
                    end;
                }
                field(Large; LargeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                    end;
                }
                field(Named; NamedVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Named=' + Format(NamedVar.AsInteger()) + ';';
                    end;
                }
                field(Seen; Seen) { ApplicationArea = All; }
            }
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Col; ColVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Col=' + Format(ColVar.AsInteger()) + ';';
                    end;
                }
            }
        }
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
        MidVar: Enum "LT RqBlank Mid";
        TwoVar: Enum "LT RqBlank Two";
        LargeVar: Enum "LT RqBlank Large";
        NamedVar: Enum "LT RqBlank Named";
        ColVar: Enum "LT RqBlank Ext";
        Seen: Text;
}

page 69357 "LT PvBlank Row Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PvBlank Row";

    layout
    {
        area(Content)
        {
            group(Choices)
            {
                field(Ext; ExtVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                    end;
                }
                field(Large; LargeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                    end;
                }
                field(Seen; Seen) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
        LargeVar: Enum "LT RqBlank Large";
        Seen: Text;
}

page 69358 "LT PvBlank Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Choices)
            {
                field(Ext; ExtVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                    end;
                }
                field(Large; LargeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                    end;
                }
                field(Seen; Seen) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
        LargeVar: Enum "LT RqBlank Large";
        Seen: Text;
}

page 69359 "LT PvBlank Card Part"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Choices)
            {
                field(Ext; ExtVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                    end;
                }
                field(Large; LargeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                    end;
                }
                field(Seen; Seen) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
        LargeVar: Enum "LT RqBlank Large";
        Seen: Text;
}

page 69360 "LT PvBlank List Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Choices)
            {
                field(Ext; ExtVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                    end;
                }
                field(Large; LargeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                    end;
                }
                field(Seen; Seen) { ApplicationArea = All; }
            }
        }
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
        LargeVar: Enum "LT RqBlank Large";
        Seen: Text;
}

page 69361 "LT PvBlank Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(CardPart; "LT PvBlank Card Part") { ApplicationArea = All; }
            part(ListPart; "LT PvBlank List Part") { ApplicationArea = All; }
        }
    }
}

codeunit 69354 "LT PvBlank Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: spaces typed on a card without a source table.
    [Test]
    procedure CardNoSourceOpenEdit()
    var
        TP: TestPage "LT PvBlank Card";
    begin
        Clear(Observer);
        TP.OpenEdit();
        DriveCardNoSourceOpenEdit(TP);
        Observer.Observe('Seen', TP.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Mid', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Two', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Named', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Mid=0;Mid=1;Mid=0;Mid=1;Mid=0;Mid=1;Two=0;Two=2;Two=0;Two=2;Two=0;Two=2;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;Named=1;Named=0;Named=1;Named=0;Named=1;Named=0;');
        Observer.Verify();
    end;

    // CLAIM: the same on a list without a source table.
    [Test]
    procedure ListNoSource()
    var
        TP: TestPage "LT PvBlank List";
    begin
        Clear(Observer);
        TP.OpenEdit();
        DriveListNoSource(TP);
        Observer.Observe('Seen', TP.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Verify();
    end;

    // CLAIM: the same on a list that shows two rows.
    [Test]
    procedure ListTwoRows()
    var
        TP: TestPage "LT PvBlank Row List";
    begin
        Clear(Observer);
        Rows(2);
        TP.OpenEdit();
        DriveListTwoRows(TP);
        Observer.Observe('Seen', TP.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Mid', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Two', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Named', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Col', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Mid=0;Mid=1;Mid=0;Mid=1;Mid=0;Mid=1;Two=0;Two=2;Two=0;Two=2;Two=0;Two=2;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;Named=1;Named=0;Named=1;Named=0;Named=1;Named=0;Col=1;Col=0;Col=1;Col=0;Col=1;Col=0;');
        Observer.Verify();
    end;

    // CLAIM: the same on a list that shows one row.
    [Test]
    procedure ListOneRow()
    var
        TP: TestPage "LT PvBlank Row List";
    begin
        Clear(Observer);
        Rows(1);
        TP.OpenEdit();
        DriveListOneRow(TP);
        Observer.Observe('Seen', TP.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Col', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;Col=1;Col=0;Col=1;Col=0;Col=1;Col=0;');
        Observer.Verify();
    end;

    // CLAIM: the same on a list without rows.
    [Test]
    procedure ListNoRows()
    var
        TP: TestPage "LT PvBlank Row List";
    begin
        Clear(Observer);
        Rows(0);
        TP.OpenEdit();
        DriveListNoRows(TP);
        Observer.Observe('Seen', TP.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Col', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;Col=1;Col=0;Col=1;Col=0;Col=1;Col=0;');
        Observer.Verify();
    end;

    // CLAIM: the same on a card whose source table is empty.
    [Test]
    procedure CardWithoutRow()
    var
        TP: TestPage "LT PvBlank Row Card";
    begin
        Clear(Observer);
        Rows(0);
        TP.OpenEdit();
        DriveCardWithoutRow(TP);
        Observer.Observe('Seen', TP.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Verify();
    end;

    // CLAIM: the same on a StandardDialog without a source table.
    [Test]
    procedure StandardDialog()
    var
        TP: TestPage "LT PvBlank Dialog";
    begin
        Clear(Observer);
        TP.OpenEdit();
        DriveStandardDialog(TP);
        Observer.Observe('Seen', TP.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Verify();
    end;

    // CLAIM: the same on a CardPart without a source table.
    [Test]
    procedure CardPart()
    var
        TP: TestPage "LT PvBlank Host";
    begin
        Clear(Observer);
        TP.OpenEdit();
        DriveCardPart(TP);
        Observer.Observe('Seen', TP.CardPart.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Verify();
    end;

    // CLAIM: the same on a ListPart without a source table.
    [Test]
    procedure ListPart()
    var
        TP: TestPage "LT PvBlank Host";
    begin
        Clear(Observer);
        TP.OpenEdit();
        DriveListPart(TP);
        Observer.Observe('Seen', TP.ListPart.Seen.Value());
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Verify();
    end;

    // CLAIM: the same on a StandardDialog run modally.
    [Test]
    [HandlerFunctions('DialogHandler')]
    procedure ModalDialog()
    begin
        Clear(Observer);
        Page.RunModal(Page::"LT PvBlank Dialog");
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure DialogHandler(var TP: TestPage "LT PvBlank Dialog")
    begin
        DriveModal(TP);
        Observer.Observe('Seen', TP.Seen.Value());
        TP.OK().Invoke();
    end;

    local procedure Entries() Result: List of [Text]
    begin
        Result.Add(' ');
        Result.Add('  ');
        Result.Add('          ');
    end;

    local procedure Rows(Count: Integer)
    var
        Row: Record "LT PvBlank Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Count do begin
            Row.Id := i;
            Row.Insert();
        end;
    end;

    local procedure DriveCardNoSourceOpenEdit(var TP: TestPage "LT PvBlank Card")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardNoSourceOpenEdit(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardNoSourceOpenEdit(TP, 2, Entry);
        Observer.Observe('Mid', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardNoSourceOpenEdit(TP, 3, Entry);
        Observer.Observe('Two', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardNoSourceOpenEdit(TP, 4, Entry);
        Observer.Observe('Large', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardNoSourceOpenEdit(TP, 5, Entry);
        Observer.Observe('Named', Got);
    end;

    local procedure StepDriveCardNoSourceOpenEdit(var TP: TestPage "LT PvBlank Card"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveCardNoSourceOpenEdit(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveCardNoSourceOpenEdit(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveCardNoSourceOpenEdit(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveCardNoSourceOpenEdit(var TP: TestPage "LT PvBlank Card"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Ext.SetValue(Entry);
            101:
                TP.Ext.SetValue('First');
            2:
                TP.Mid.SetValue(Entry);
            102:
                TP.Mid.SetValue('First');
            3:
                TP.Two.SetValue(Entry);
            103:
                TP.Two.SetValue('Alpha');
            4:
                TP.Large.SetValue(Entry);
            104:
                TP.Large.SetValue('Alpha');
            5:
                TP.Named.SetValue(Entry);
            105:
                TP.Named.SetValue('Alpha');
        end;
    end;

    local procedure ReadDriveCardNoSourceOpenEdit(var TP: TestPage "LT PvBlank Card"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.Ext.Value());
            2:
                exit(TP.Mid.Value());
            3:
                exit(TP.Two.Value());
            4:
                exit(TP.Large.Value());
            5:
                exit(TP.Named.Value());
        end;
    end;

    local procedure DriveListNoSource(var TP: TestPage "LT PvBlank List")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListNoSource(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListNoSource(TP, 2, Entry);
        Observer.Observe('Large', Got);
    end;

    local procedure StepDriveListNoSource(var TP: TestPage "LT PvBlank List"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveListNoSource(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveListNoSource(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveListNoSource(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveListNoSource(var TP: TestPage "LT PvBlank List"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Ext.SetValue(Entry);
            101:
                TP.Ext.SetValue('First');
            2:
                TP.Large.SetValue(Entry);
            102:
                TP.Large.SetValue('Alpha');
        end;
    end;

    local procedure ReadDriveListNoSource(var TP: TestPage "LT PvBlank List"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.Ext.Value());
            2:
                exit(TP.Large.Value());
        end;
    end;

    local procedure DriveListTwoRows(var TP: TestPage "LT PvBlank Row List")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListTwoRows(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListTwoRows(TP, 2, Entry);
        Observer.Observe('Mid', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListTwoRows(TP, 3, Entry);
        Observer.Observe('Two', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListTwoRows(TP, 4, Entry);
        Observer.Observe('Large', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListTwoRows(TP, 5, Entry);
        Observer.Observe('Named', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListTwoRows(TP, 6, Entry);
        Observer.Observe('Col', Got);
    end;

    local procedure StepDriveListTwoRows(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveListTwoRows(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveListTwoRows(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveListTwoRows(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveListTwoRows(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Ext.SetValue(Entry);
            101:
                TP.Ext.SetValue('First');
            2:
                TP.Mid.SetValue(Entry);
            102:
                TP.Mid.SetValue('First');
            3:
                TP.Two.SetValue(Entry);
            103:
                TP.Two.SetValue('Alpha');
            4:
                TP.Large.SetValue(Entry);
            104:
                TP.Large.SetValue('Alpha');
            5:
                TP.Named.SetValue(Entry);
            105:
                TP.Named.SetValue('Alpha');
            6:
                TP.Col.SetValue(Entry);
            106:
                TP.Col.SetValue('First');
        end;
    end;

    local procedure ReadDriveListTwoRows(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.Ext.Value());
            2:
                exit(TP.Mid.Value());
            3:
                exit(TP.Two.Value());
            4:
                exit(TP.Large.Value());
            5:
                exit(TP.Named.Value());
            6:
                exit(TP.Col.Value());
        end;
    end;

    local procedure DriveListOneRow(var TP: TestPage "LT PvBlank Row List")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListOneRow(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListOneRow(TP, 2, Entry);
        Observer.Observe('Large', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListOneRow(TP, 3, Entry);
        Observer.Observe('Col', Got);
    end;

    local procedure StepDriveListOneRow(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveListOneRow(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveListOneRow(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveListOneRow(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveListOneRow(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Ext.SetValue(Entry);
            101:
                TP.Ext.SetValue('First');
            2:
                TP.Large.SetValue(Entry);
            102:
                TP.Large.SetValue('Alpha');
            3:
                TP.Col.SetValue(Entry);
            103:
                TP.Col.SetValue('First');
        end;
    end;

    local procedure ReadDriveListOneRow(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.Ext.Value());
            2:
                exit(TP.Large.Value());
            3:
                exit(TP.Col.Value());
        end;
    end;

    local procedure DriveListNoRows(var TP: TestPage "LT PvBlank Row List")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListNoRows(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListNoRows(TP, 2, Entry);
        Observer.Observe('Large', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListNoRows(TP, 3, Entry);
        Observer.Observe('Col', Got);
    end;

    local procedure StepDriveListNoRows(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveListNoRows(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveListNoRows(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveListNoRows(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveListNoRows(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Ext.SetValue(Entry);
            101:
                TP.Ext.SetValue('First');
            2:
                TP.Large.SetValue(Entry);
            102:
                TP.Large.SetValue('Alpha');
            3:
                TP.Col.SetValue(Entry);
            103:
                TP.Col.SetValue('First');
        end;
    end;

    local procedure ReadDriveListNoRows(var TP: TestPage "LT PvBlank Row List"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.Ext.Value());
            2:
                exit(TP.Large.Value());
            3:
                exit(TP.Col.Value());
        end;
    end;

    local procedure DriveCardWithoutRow(var TP: TestPage "LT PvBlank Row Card")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardWithoutRow(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardWithoutRow(TP, 2, Entry);
        Observer.Observe('Large', Got);
    end;

    local procedure StepDriveCardWithoutRow(var TP: TestPage "LT PvBlank Row Card"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveCardWithoutRow(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveCardWithoutRow(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveCardWithoutRow(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveCardWithoutRow(var TP: TestPage "LT PvBlank Row Card"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Ext.SetValue(Entry);
            101:
                TP.Ext.SetValue('First');
            2:
                TP.Large.SetValue(Entry);
            102:
                TP.Large.SetValue('Alpha');
        end;
    end;

    local procedure ReadDriveCardWithoutRow(var TP: TestPage "LT PvBlank Row Card"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.Ext.Value());
            2:
                exit(TP.Large.Value());
        end;
    end;

    local procedure DriveStandardDialog(var TP: TestPage "LT PvBlank Dialog")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveStandardDialog(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveStandardDialog(TP, 2, Entry);
        Observer.Observe('Large', Got);
    end;

    local procedure StepDriveStandardDialog(var TP: TestPage "LT PvBlank Dialog"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveStandardDialog(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveStandardDialog(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveStandardDialog(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveStandardDialog(var TP: TestPage "LT PvBlank Dialog"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Ext.SetValue(Entry);
            101:
                TP.Ext.SetValue('First');
            2:
                TP.Large.SetValue(Entry);
            102:
                TP.Large.SetValue('Alpha');
        end;
    end;

    local procedure ReadDriveStandardDialog(var TP: TestPage "LT PvBlank Dialog"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.Ext.Value());
            2:
                exit(TP.Large.Value());
        end;
    end;

    local procedure DriveCardPart(var TP: TestPage "LT PvBlank Host")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardPart(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveCardPart(TP, 2, Entry);
        Observer.Observe('Large', Got);
    end;

    local procedure StepDriveCardPart(var TP: TestPage "LT PvBlank Host"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveCardPart(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveCardPart(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveCardPart(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveCardPart(var TP: TestPage "LT PvBlank Host"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.CardPart.Ext.SetValue(Entry);
            101:
                TP.CardPart.Ext.SetValue('First');
            2:
                TP.CardPart.Large.SetValue(Entry);
            102:
                TP.CardPart.Large.SetValue('Alpha');
        end;
    end;

    local procedure ReadDriveCardPart(var TP: TestPage "LT PvBlank Host"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.CardPart.Ext.Value());
            2:
                exit(TP.CardPart.Large.Value());
        end;
    end;

    local procedure DriveListPart(var TP: TestPage "LT PvBlank Host")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListPart(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveListPart(TP, 2, Entry);
        Observer.Observe('Large', Got);
    end;

    local procedure StepDriveListPart(var TP: TestPage "LT PvBlank Host"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveListPart(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveListPart(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveListPart(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveListPart(var TP: TestPage "LT PvBlank Host"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.ListPart.Ext.SetValue(Entry);
            101:
                TP.ListPart.Ext.SetValue('First');
            2:
                TP.ListPart.Large.SetValue(Entry);
            102:
                TP.ListPart.Large.SetValue('Alpha');
        end;
    end;

    local procedure ReadDriveListPart(var TP: TestPage "LT PvBlank Host"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.ListPart.Ext.Value());
            2:
                exit(TP.ListPart.Large.Value());
        end;
    end;

    local procedure DriveModal(var TP: TestPage "LT PvBlank Dialog")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveModal(TP, 1, Entry);
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do
            Got += StepDriveModal(TP, 2, Entry);
        Observer.Observe('Large', Got);
    end;

    local procedure StepDriveModal(var TP: TestPage "LT PvBlank Dialog"; Ctl: Integer; Entry: Text) Outcome: Text
    begin
        if not TryDriveModal(TP, Ctl + 100, '') then
            Outcome := 'reset!' + GetLastErrorText();
        if TryDriveModal(TP, Ctl, Entry) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorText();
        ClearLastError();
        exit(Outcome + '[' + ReadDriveModal(TP, Ctl) + '];');
    end;

    [TryFunction]
    local procedure TryDriveModal(var TP: TestPage "LT PvBlank Dialog"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Ext.SetValue(Entry);
            101:
                TP.Ext.SetValue('First');
            2:
                TP.Large.SetValue(Entry);
            102:
                TP.Large.SetValue('Alpha');
        end;
    end;

    local procedure ReadDriveModal(var TP: TestPage "LT PvBlank Dialog"; Ctl: Integer): Text
    begin
        case Ctl of
            1:
                exit(TP.Ext.Value());
            2:
                exit(TP.Large.Value());
        end;
    end;
}
