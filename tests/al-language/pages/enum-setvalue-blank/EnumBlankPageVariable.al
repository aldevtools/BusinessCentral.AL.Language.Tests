// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 69354, pages 69354-69362, test codeunit 69354; the "LT RqBlank" enums of EnumBlankRequestPage.al
// Probe: al-runner issue 12520. A text of spaces typed into an Enum control bound to a page variable, where one member has the
// caption ' ', on a page without a source table, on a list and on a card without a row. Measured on BC 27.5, 28.5 and 29.0 with the same values.
// Result: one, two and ten spaces select the blank member: the control shows ' ', OnValidate runs and reads the member's
//   ordinal. The member may stand first or later, have ordinal 0, 1, 2 or 1000 and a blank or another name. The page may be a
//   card, list, StandardDialog (also run modally), CardPart or ListPart without a source table, a list with 0, 1 or 2 rows (also
//   from a repeater column) or a card whose source table is empty. An enumextension of the same or another app may add the
//   blank member. On a card without a source table, also run modally, an Integer that is no member (-1, or 5 between or past
//   the ordinals) raises TestValidation naming the held ordinal, for an Enum and an Option.
// Not asserted here: OpenNew (on a card without a source table BC refused the open itself with a permission error in the
//   observe run), the empty text, a text in a
//   Variant, a control of a page extension.
// BC versions: 27, 28, 29

// local object: the source rows of the list and card shapes
table 69354 "LT PvBlank Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: variable controls on a card without a source table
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

// local object: variable controls on a list without a source table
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

// local object: variable controls on a list with rows, also in its repeater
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

// local object: variable controls on a card whose source table is empty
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

// local object: variable controls on a StandardDialog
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

// local object: variable controls on a CardPart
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

// local object: variable controls on a ListPart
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

// local object: hosts the two parts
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

// local object: blank members added by enumextensions, and non-member Integers
page 69362 "LT PvBlank Origin"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Extended; ExtendedVar)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Seen += 'Extended=' + Format(ExtendedVar.AsInteger()) + ';';
                end;
            }
            field(OtherApp; OtherAppVar)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Seen += 'OtherApp=' + Format(OtherAppVar.AsInteger()) + ';';
                end;
            }
            field(Large; LargeVar) { ApplicationArea = All; }
            field(Opt; OptVar) { ApplicationArea = All; }
            field(Seen; Seen) { ApplicationArea = All; }
        }
    }

    var
        ExtendedVar: Enum "LT RqBlank Extended";
        OtherAppVar: Enum "LT RqBlank Other App";
        LargeVar: Enum "LT RqBlank Large";
        OptVar: Option " ",A,B;
        Seen: Text;
}

codeunit 69354 "LT PvBlank Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: spaces typed on a card without a source table.
    [Test]
    procedure TestPage_SetValue_SpacesOnCardWithoutSource_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Card";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnListWithoutSource_SelectsBlank()
    var
        TP: TestPage "LT PvBlank List";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnListWithTwoRows_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Row List";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnListWithOneRow_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Row List";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnListWithoutRows_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Row List";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnCardWithoutRow_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Row Card";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnStandardDialog_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Dialog";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnCardPart_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Host";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnListPart_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Host";
    begin
        Initialize();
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
    procedure TestPage_SetValue_SpacesOnModalDialog_SelectsBlank()
    begin
        Initialize();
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

    // CLAIM: a blank member added by an enumextension, of this app or another app's enum, is selected on a page.
    [Test]
    procedure TestPage_SetValue_SpacesForBlankFromExtension_SelectsBlank()
    var
        TP: TestPage "LT PvBlank Origin";
    begin
        Initialize();
        TP.OpenEdit();
        Spaces(TP);
        Observer.Expect('Extended', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('OtherApp', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Extended=0;OtherApp=0;Extended=69866;OtherApp=69867;Extended=0;OtherApp=0;Extended=69866;OtherApp=69867;Extended=0;OtherApp=0;Extended=69866;OtherApp=69867;');
        Observer.Verify();
    end;

    // CLAIM: Integers that are no member, negative or in a gap, on a card without a source table.
    [Test]
    procedure TestPage_SetValue_NonMemberIntegerOnCardWithoutSource_Raises()
    var
        TP: TestPage "LT PvBlank Origin";
    begin
        Initialize();
        TP.OpenEdit();
        Integers(TP);
        Observer.Expect('Large -1', 'TestValidation: Validation error for Field: Large,  Message = ''Your entry of ''0'' is not an acceptable value for ''Large''.''[0]');
        Observer.Expect('Large 5', 'TestValidation: Validation error for Field: Large,  Message = ''Your entry of ''0'' is not an acceptable value for ''Large''.''[0]');
        Observer.Expect('Opt -1', 'TestValidation: Validation error for Field: Opt,  Message = ''Your entry of ''2'' is not an acceptable value for ''Opt''.''[2]');
        Observer.Expect('Opt 5', 'TestValidation: Validation error for Field: Opt,  Message = ''Your entry of ''2'' is not an acceptable value for ''Opt''.''[2]');
        Observer.Verify();
    end;

    // CLAIM: spaces on the same card run modally.
    [Test]
    [HandlerFunctions('SpacesHandler')]
    procedure TestPage_SetValue_SpacesOnModalCard_SelectsBlank()
    begin
        Initialize();
        Page.RunModal(Page::"LT PvBlank Origin");
        Observer.Expect('Extended', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('OtherApp', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Extended=0;OtherApp=0;Extended=69866;OtherApp=69867;Extended=0;OtherApp=0;Extended=69866;OtherApp=69867;Extended=0;OtherApp=0;Extended=69866;OtherApp=69867;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure SpacesHandler(var TP: TestPage "LT PvBlank Origin")
    begin
        Spaces(TP);
    end;

    // CLAIM: the same Integers on the card run modally.
    [Test]
    [HandlerFunctions('IntegersHandler')]
    procedure TestPage_SetValue_NonMemberIntegerOnModalCard_Raises()
    begin
        Initialize();
        Page.RunModal(Page::"LT PvBlank Origin");
        Observer.Expect('Large -1', 'TestValidation: Validation error for Field: Large,  Message = ''Your entry of ''0'' is not an acceptable value for ''Large''.''[0]');
        Observer.Expect('Large 5', 'TestValidation: Validation error for Field: Large,  Message = ''Your entry of ''0'' is not an acceptable value for ''Large''.''[0]');
        Observer.Expect('Opt -1', 'TestValidation: Validation error for Field: Opt,  Message = ''Your entry of ''2'' is not an acceptable value for ''Opt''.''[2]');
        Observer.Expect('Opt 5', 'TestValidation: Validation error for Field: Opt,  Message = ''Your entry of ''2'' is not an acceptable value for ''Opt''.''[2]');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure IntegersHandler(var TP: TestPage "LT PvBlank Origin")
    begin
        Integers(TP);
    end;

    local procedure Spaces(var TP: TestPage "LT PvBlank Origin")
    var
        Entry: Text;
        Extended: Text;
        OtherApp: Text;
    begin
        foreach Entry in Entries() do begin
            if not TrySetOrigin(TP, 1, 'Alpha') then
                Extended += 'reset!';
            if not TrySetOrigin(TP, 2, 'Alpha') then
                OtherApp += 'reset!';
            if TrySetOrigin(TP, 1, Entry) then
                Extended += 'ok'
            else
                Extended += GetLastErrorText();
            Extended += '[' + TP.Extended.Value() + '];';
            if TrySetOrigin(TP, 2, Entry) then
                OtherApp += 'ok'
            else
                OtherApp += GetLastErrorText();
            OtherApp += '[' + TP.OtherApp.Value() + '];';
        end;
        Observer.Observe('Extended', Extended);
        Observer.Observe('OtherApp', OtherApp);
        Observer.Observe('Seen', TP.Seen.Value());
    end;

    local procedure Integers(var TP: TestPage "LT PvBlank Origin")
    begin
        One(TP, 3, -1, 'Large -1');
        One(TP, 3, 5, 'Large 5');
        One(TP, 4, -1, 'Opt -1');
        One(TP, 4, 5, 'Opt 5');
    end;

    local procedure One(var TP: TestPage "LT PvBlank Origin"; Ctl: Integer; Number: Integer; Name: Text)
    var
        Outcome: Text;
    begin
        if Ctl = 3 then begin
            if not TrySetOrigin(TP, 3, 'Alpha') then
                Outcome := 'reset!';
        end else
            if not TrySetOrigin(TP, 4, 'B') then
                Outcome := 'reset!';
        ClearLastError();
        if TrySetNumber(TP, Ctl, Number) then
            Outcome += 'ok'
        else
            Outcome += GetLastErrorCode() + ': ' + GetLastErrorText();
        if Ctl = 3 then
            Observer.Observe(Name, Outcome + '[' + TP.Large.Value() + ']')
        else
            Observer.Observe(Name, Outcome + '[' + TP.Opt.Value() + ']');
    end;

    [TryFunction]
    local procedure TrySetOrigin(var TP: TestPage "LT PvBlank Origin"; Ctl: Integer; Entry: Text)
    begin
        case Ctl of
            1:
                TP.Extended.SetValue(Entry);
            2:
                TP.OtherApp.SetValue(Entry);
            3:
                TP.Large.SetValue(Entry);
            4:
                TP.Opt.SetValue(Entry);
        end;
    end;

    [TryFunction]
    local procedure TrySetNumber(var TP: TestPage "LT PvBlank Origin"; Ctl: Integer; Number: Integer)
    begin
        if Ctl = 3 then
            TP.Large.SetValue(Number)
        else
            TP.Opt.SetValue(Number);
    end;

    local procedure Entries() Result: List of [Text]
    begin
        Result.Add(' ');
        Result.Add('  ');
        Result.Add('          ');
    end;

    local procedure Initialize()
    var
        Row: Record "LT PvBlank Row";
    begin
        Clear(Observer);
        Row.DeleteAll();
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
