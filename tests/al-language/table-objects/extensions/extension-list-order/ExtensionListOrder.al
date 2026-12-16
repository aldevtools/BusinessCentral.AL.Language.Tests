// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/enum/enum-ordinals--method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-keyindex-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); own enums 59530, 59534 and 59565 with enumextensions 59531 to 59533, 59535 to 59537 and 59566 to 59568; own tables 59538,
//   59539 and 59543 with tableextensions 59540 to 59542 and 59544 to 59546; own pages 59548, 59552 and 59564 with pageextensions 59549 to 59551 and 59553 to 59555;
//   log codeunit 59547; test codeunit 59556. The extensions of the _Files tests are in the files Beta.al, alpha.al and gamma.al of the folder files.
// local object: the objects themselves, their ids, their names and the files they are in are what the tests measure.
// Probe (AL Runner issue 10886): when several extensions of one app extend one enum, one table or one page, in which order does AL see the values of the enum
//   (Enum.Ordinals and Names, FieldRef.GetEnumValueOrdinal, GetEnumValueName, GetEnumValueCaption, OptionMembers,
//   OptionString and OptionCaption, the table Field, a page's options), the keys of
//   the table (RecordRef.KeyIndex) and the triggers of the page extensions?
//   FieldIndexKeyOrder.al (corpus pull request 2321) and FieldIndexFolders.al (2336) measure the same for the fields of a table: the file, upper and lower case
//   alike, then the place in the file.
// Known from the corpus: the values of one enumextension come after those of the enum, both as declared (codeunit "LT CW Enum Ordinals"); the keys of one
//   tableextension come after those of the table and before $systemId (codeunit "LT Y82 Sec Tests", 2000000000 below); page extensions run after the page, by
//   object id where the id order is also the place in the file (codeunit "Probe Page Ext Base Members"). Triggers of table extensions: SaoOrderTests.al.
// The _OneFile tests have three extensions in this file, P1, P2 and P3 in the order of their place; the object id of P1 is higher than that of P3.
// Candidate rules, each with the result it gives.
// Enum.._OneFile, the ordinals; the names are V and the ordinal:
//   the place in the file                 20,5,31,30,11,10,41,40
//   the last one first                    20,5,41,40,11,10,31,30
//   the object id                         20,5,41,40,31,30,11,10
//   the name of the extension             20,5,11,10,41,40,31,30
//   the lowest ordinal of the extension   20,5,11,10,31,30,41,40
//   every ordinal, the enum included      5,10,11,20,30,31,40,41
// Enum.._Files:
//   the name of the file, case alike      20,5,33,32,13,12,23,22
//   the name of the file by its codes     20,5,13,12,33,32,23,22
//   the last file first, case alike       20,5,23,22,13,12,33,32
//   the object id                         20,5,23,22,33,32,13,12
//   the name of the extension             20,5,33,32,23,22,13,12
//   the lowest ordinal of the extension   20,5,13,12,23,22,33,32
//   every ordinal, the enum included      5,12,13,20,22,23,32,33
// Keys_OneFile, the number of the first field of each key:
//   the place in the file                 1,2,59559,59558,59557,59560,2000000000
//   the last one first                    1,2,59560,59558,59557,59559,2000000000
//   the object id                         1,2,59560,59559,59558,59557,2000000000
//   the name of the extension             1,2,59558,59557,59560,59559,2000000000
//   the number of the key field           1,2,59557,59558,59559,59560,2000000000
//   the name of the key                   1,2,59559,59560,59557,59558,2000000000
// Keys_Files (the names of the keys go with the names of the extensions):
//   the name of the file, case alike      1,59563,59561,59562,2000000000
//   the name of the file by its codes     1,59561,59563,59562,2000000000
//   the last file first, case alike       1,59562,59561,59563,2000000000
//   the object id                         1,59562,59563,59561,2000000000
//   the name of the extension             1,59563,59562,59561,2000000000
//   the number of the key field           1,59561,59562,59563,2000000000
// Pages_OneFile, OnOpenPage and OnClosePage:
//   the place in the file                 Base;P1;P2;P3;
//   the last one first                    Base;P3;P2;P1;
//   the object id                         Base;P3;P1;P2;
//   the name of the extension             Base;P2;P3;P1;
// Pages_Files:
//   the name of the file, case alike      Base;alpha;Beta;gamma;
//   the name of the file by its codes     Base;Beta;alpha;gamma;
//   the last file first, case alike       Base;gamma;Beta;alpha;
//   the object id                         Base;gamma;alpha;Beta;
//   the name of the extension             Base;alpha;gamma;Beta;
// EnumOptionCaptions_Captions and EnumIndexCaptions_Captions, values with a Caption that is not their name (Cap and a letter):
//   the place in the file                 Cap H,Cap G,Cap A,Cap B,Cap C,Cap D,Cap E,Cap F
//   the last one first                    Cap H,Cap G,Cap E,Cap F,Cap C,Cap D,Cap A,Cap B
//   the object id                         Cap H,Cap G,Cap E,Cap F,Cap A,Cap B,Cap C,Cap D
//   the name of the extension             Cap H,Cap G,Cap C,Cap D,Cap E,Cap F,Cap A,Cap B
//   the lowest ordinal of the extension   Cap H,Cap G,Cap C,Cap D,Cap A,Cap B,Cap E,Cap F
//   the caption                           Cap A,Cap B,Cap C,Cap D,Cap E,Cap F,Cap G,Cap H
//   the names instead of the captions     V20,V5,V41,V40,V31,V30,V11,V10
// Measured by CI on BC 27.5 and 28.5: all tests but those of the next paragraph. The enum values come by the object id, in every reader; the keys by file and place,
//   as the fields of a table; the page triggers by object id. BC 29.0 has read the same for Enum.Ordinals, GetEnumValueOrdinal, the keys and the page triggers only.
// EXPECTED, not measured yet: EnumIndexCaptions_OneFile, _Files and _Captions (GetEnumValueCaption), EnumOptionString_OneFile and _Files (OptionString of a
//   FieldRef) and EnumOptionCaptions_Captions. Predicted from the other readers: the object id.
// Not measured: extensions of several apps, an extension of an object of another app.
// BC versions: 27, 28, 29 by CI

enum 59530 "LT XLO One Enum"
{
    Extensible = true;

    value(20; V20) { }
    value(5; V5) { }
}

enumextension 59532 "LT XLO One Enum C" extends "LT XLO One Enum"
{
    value(31; V31) { }
    value(30; V30) { }
}

enumextension 59533 "LT XLO One Enum A" extends "LT XLO One Enum"
{
    value(11; V11) { }
    value(10; V10) { }
}

enumextension 59531 "LT XLO One Enum B" extends "LT XLO One Enum"
{
    value(41; V41) { }
    value(40; V40) { }
}

enum 59534 "LT XLO Files Enum"
{
    Extensible = true;

    value(20; V20) { }
    value(5; V5) { }
}

enum 59565 "LT XLO Caption Enum"
{
    Extensible = true;

    value(20; V20) { Caption = 'Cap H'; }
    value(5; V5) { Caption = 'Cap G'; }
}

enumextension 59567 "LT XLO Caption Enum C" extends "LT XLO Caption Enum"
{
    value(31; V31) { Caption = 'Cap A'; }
    value(30; V30) { Caption = 'Cap B'; }
}

enumextension 59568 "LT XLO Caption Enum A" extends "LT XLO Caption Enum"
{
    value(11; V11) { Caption = 'Cap C'; }
    value(10; V10) { Caption = 'Cap D'; }
}

enumextension 59566 "LT XLO Caption Enum B" extends "LT XLO Caption Enum"
{
    value(41; V41) { Caption = 'Cap E'; }
    value(40; V40) { Caption = 'Cap F'; }
}

table 59538 "LT XLO Values"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; OneFile; Enum "LT XLO One Enum") { }
        field(3; Files; Enum "LT XLO Files Enum") { }
        field(4; Captions; Enum "LT XLO Caption Enum") { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 59539 "LT XLO One Keys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByAmount; Amount) { }
    }
}

tableextension 59541 "LT XLO One Keys C" extends "LT XLO One Keys"
{
    fields
    {
        field(59559; F59559; Integer) { }
    }

    keys
    {
        key(KeyA; F59559) { }
    }
}

tableextension 59542 "LT XLO One Keys A" extends "LT XLO One Keys"
{
    fields
    {
        field(59557; F59557; Integer) { }
        field(59558; F59558; Integer) { }
    }

    keys
    {
        key(KeyD; F59558) { }
        key(KeyC; F59557) { }
    }
}

tableextension 59540 "LT XLO One Keys B" extends "LT XLO One Keys"
{
    fields
    {
        field(59560; F59560; Integer) { }
    }

    keys
    {
        key(KeyB; F59560) { }
    }
}

table 59543 "LT XLO Files Keys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 59548 "LT XLO One Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Amount; AmountValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    XloLog.Add('before', 'Base');
                    XloLog.Add('after', 'Base');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        XloLog.Add('open', 'Base');
    end;

    trigger OnClosePage()
    begin
        XloLog.Add('close', 'Base');
    end;

    var
        XloLog: Codeunit "LT XLO Log";
        AmountValue: Integer;
}

pageextension 59550 "LT XLO One Card C" extends "LT XLO One Card"
{
    layout
    {
        modify(Amount)
        {
            trigger OnBeforeValidate()
            begin
                XloLog.Add('before', 'P1');
            end;

            trigger OnAfterValidate()
            begin
                XloLog.Add('after', 'P1');
            end;
        }
    }

    trigger OnOpenPage()
    begin
        XloLog.Add('open', 'P1');
    end;

    trigger OnClosePage()
    begin
        XloLog.Add('close', 'P1');
    end;

    var
        XloLog: Codeunit "LT XLO Log";
}

pageextension 59551 "LT XLO One Card A" extends "LT XLO One Card"
{
    layout
    {
        modify(Amount)
        {
            trigger OnBeforeValidate()
            begin
                XloLog.Add('before', 'P2');
            end;

            trigger OnAfterValidate()
            begin
                XloLog.Add('after', 'P2');
            end;
        }
    }

    trigger OnOpenPage()
    begin
        XloLog.Add('open', 'P2');
    end;

    trigger OnClosePage()
    begin
        XloLog.Add('close', 'P2');
    end;

    var
        XloLog: Codeunit "LT XLO Log";
}

pageextension 59549 "LT XLO One Card B" extends "LT XLO One Card"
{
    layout
    {
        modify(Amount)
        {
            trigger OnBeforeValidate()
            begin
                XloLog.Add('before', 'P3');
            end;

            trigger OnAfterValidate()
            begin
                XloLog.Add('after', 'P3');
            end;
        }
    }

    trigger OnOpenPage()
    begin
        XloLog.Add('open', 'P3');
    end;

    trigger OnClosePage()
    begin
        XloLog.Add('close', 'P3');
    end;

    var
        XloLog: Codeunit "LT XLO Log";
}

page 59552 "LT XLO Files Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Amount; AmountValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    XloLog.Add('before', 'Base');
                    XloLog.Add('after', 'Base');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        XloLog.Add('open', 'Base');
    end;

    trigger OnClosePage()
    begin
        XloLog.Add('close', 'Base');
    end;

    var
        XloLog: Codeunit "LT XLO Log";
        AmountValue: Integer;
}

page 59564 "LT XLO Options Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(OneFile; OneFileValue) { ApplicationArea = All; }
            field(Files; FilesValue) { ApplicationArea = All; }
        }
    }

    var
        OneFileValue: Enum "LT XLO One Enum";
        FilesValue: Enum "LT XLO Files Enum";
}

codeunit 59547 "LT XLO Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Clean()
    begin
        Clear(Entries);
    end;

    procedure Add(Kind: Text; Entry: Text)
    begin
        Entries.Set(Kind, Read(Kind) + Entry + ';');
    end;

    procedure Read(Kind: Text): Text
    begin
        if Entries.ContainsKey(Kind) then
            exit(Entries.Get(Kind));
        exit('');
    end;
}

codeunit 59556 "LT XLO List Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure JoinNumbers(Numbers: List of [Integer]): Text
    var
        Number: Integer;
        Joined: Text;
    begin
        foreach Number in Numbers do
            Joined += ',' + Format(Number, 0, 9);
        exit(CopyStr(Joined, 2));
    end;

    local procedure JoinTexts(Texts: List of [Text]): Text
    var
        Item: Text;
        Joined: Text;
    begin
        foreach Item in Texts do
            Joined += ',' + Item;
        exit(CopyStr(Joined, 2));
    end;

    local procedure Check(Actual: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('list', Actual);
        Observer.Expect('list', Expected);
        Observer.Verify();
    end;

    local procedure IndexOrdinals(FieldNo: Integer): Text
    var
        RR: RecordRef;
        FR: FieldRef;
        Ordinals: List of [Integer];
        i: Integer;
    begin
        RR.Open(Database::"LT XLO Values");
        FR := RR.Field(FieldNo);
        for i := 1 to FR.EnumValueCount() do
            Ordinals.Add(FR.GetEnumValueOrdinal(i));
        exit(JoinNumbers(Ordinals));
    end;

    local procedure IndexNames(FieldNo: Integer): Text
    var
        RR: RecordRef;
        FR: FieldRef;
        Names: List of [Text];
        i: Integer;
    begin
        RR.Open(Database::"LT XLO Values");
        FR := RR.Field(FieldNo);
        for i := 1 to FR.EnumValueCount() do
            Names.Add(FR.GetEnumValueName(i));
        exit(JoinTexts(Names));
    end;

    local procedure IndexCaptions(FieldNo: Integer): Text
    var
        RR: RecordRef;
        FR: FieldRef;
        Found: List of [Text];
        i: Integer;
    begin
        RR.Open(Database::"LT XLO Values");
        FR := RR.Field(FieldNo);
        for i := 1 to FR.EnumValueCount() do
            Found.Add(FR.GetEnumValueCaption(i));
        exit(JoinTexts(Found));
    end;

    local procedure OptionText(FieldNo: Integer): Text
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"LT XLO Values");
        FR := RR.Field(FieldNo);
        exit(FR.OptionString());
    end;

    local procedure Members(FieldNo: Integer): Text
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"LT XLO Values");
        FR := RR.Field(FieldNo);
        exit(FR.OptionMembers());
    end;

    local procedure Captions(FieldNo: Integer): Text
    var
        RR: RecordRef;
        FR: FieldRef;
    begin
        RR.Open(Database::"LT XLO Values");
        FR := RR.Field(FieldNo);
        exit(FR.OptionCaption());
    end;

    local procedure FieldTable(FieldNo: Integer): Text
    var
        FieldRow: Record Field;
    begin
        FieldRow.Get(Database::"LT XLO Values", FieldNo);
        exit(FieldRow.OptionString);
    end;

    local procedure CheckKeys(TableNo: Integer; ExpectedCount: Text; ExpectedOrder: Text)
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        Numbers: List of [Integer];
        i: Integer;
    begin
        RR.Open(TableNo);
        for i := 1 to RR.KeyCount() do begin
            KR := RR.KeyIndex(i);
            FR := KR.FieldIndex(1);
            Numbers.Add(FR.Number());
        end;
        Observer.Observe('count', Format(RR.KeyCount(), 0, 9));
        Observer.Observe('order', JoinNumbers(Numbers));
        Observer.Expect('count', ExpectedCount);
        Observer.Expect('order', ExpectedOrder);
        Observer.Verify();
    end;

    local procedure CheckPage(ExpectedBefore: Text; ExpectedOther: Text)
    var
        Observer: Codeunit "Probe Observer";
        XloLog: Codeunit "LT XLO Log";
    begin
        Observer.Observe('open', XloLog.Read('open'));
        Observer.Observe('before', XloLog.Read('before'));
        Observer.Observe('after', XloLog.Read('after'));
        Observer.Observe('close', XloLog.Read('close'));
        Observer.Expect('open', ExpectedOther);
        Observer.Expect('before', ExpectedBefore);
        Observer.Expect('after', ExpectedOther);
        Observer.Expect('close', ExpectedOther);
        Observer.Verify();
    end;

    // Enum.Ordinals(), three enumextensions in this file.
    [Test]
    procedure EnumOrdinals_OneFile()
    begin
        Check(JoinNumbers(Enum::"LT XLO One Enum".Ordinals()), '20,5,41,40,31,30,11,10');
    end;

    // Enum.Ordinals(), three enumextensions in three files.
    [Test]
    procedure EnumOrdinals_Files()
    begin
        Check(JoinNumbers(Enum::"LT XLO Files Enum".Ordinals()), '20,5,23,22,33,32,13,12');
    end;

    // Enum.Names(), three enumextensions in this file.
    [Test]
    procedure EnumNames_OneFile()
    begin
        Check(JoinTexts(Enum::"LT XLO One Enum".Names()), 'V20,V5,V41,V40,V31,V30,V11,V10');
    end;

    // Enum.Names(), three enumextensions in three files.
    [Test]
    procedure EnumNames_Files()
    begin
        Check(JoinTexts(Enum::"LT XLO Files Enum".Names()), 'V20,V5,V23,V22,V33,V32,V13,V12');
    end;

    // FieldRef.GetEnumValueOrdinal(i), three enumextensions in this file.
    [Test]
    procedure EnumIndexOrdinals_OneFile()
    begin
        Check(IndexOrdinals(2), '20,5,41,40,31,30,11,10');
    end;

    // FieldRef.GetEnumValueOrdinal(i), three enumextensions in three files.
    [Test]
    procedure EnumIndexOrdinals_Files()
    begin
        Check(IndexOrdinals(3), '20,5,23,22,33,32,13,12');
    end;

    // FieldRef.GetEnumValueName(i), three enumextensions in this file.
    [Test]
    procedure EnumIndexNames_OneFile()
    begin
        Check(IndexNames(2), 'V20,V5,V41,V40,V31,V30,V11,V10');
    end;

    // FieldRef.GetEnumValueName(i), three enumextensions in three files.
    [Test]
    procedure EnumIndexNames_Files()
    begin
        Check(IndexNames(3), 'V20,V5,V23,V22,V33,V32,V13,V12');
    end;

    // FieldRef.OptionMembers(), three enumextensions in this file.
    [Test]
    procedure EnumMembers_OneFile()
    begin
        Check(Members(2), 'V20,V5,V41,V40,V31,V30,V11,V10');
    end;

    // FieldRef.OptionMembers(), three enumextensions in three files.
    [Test]
    procedure EnumMembers_Files()
    begin
        Check(Members(3), 'V20,V5,V23,V22,V33,V32,V13,V12');
    end;

    // FieldRef.OptionCaption(), values without a Caption, three enumextensions in this file.
    [Test]
    procedure EnumCaption_OneFile()
    begin
        Check(Captions(2), 'V20,V5,V41,V40,V31,V30,V11,V10');
    end;

    // FieldRef.OptionCaption(), values without a Caption, three enumextensions in three files.
    [Test]
    procedure EnumCaption_Files()
    begin
        Check(Captions(3), 'V20,V5,V23,V22,V33,V32,V13,V12');
    end;

    // FieldRef.GetEnumValueCaption(i), values without a Caption, three enumextensions in this file.
    [Test]
    procedure EnumIndexCaptions_OneFile()
    begin
        Check(IndexCaptions(2), 'V20,V5,V41,V40,V31,V30,V11,V10');
    end;

    // FieldRef.GetEnumValueCaption(i), values without a Caption, three enumextensions in three files.
    [Test]
    procedure EnumIndexCaptions_Files()
    begin
        Check(IndexCaptions(3), 'V20,V5,V23,V22,V33,V32,V13,V12');
    end;

    // FieldRef.GetEnumValueCaption(i), values with a Caption, three enumextensions in this file.
    [Test]
    procedure EnumIndexCaptions_Captions()
    begin
        Check(IndexCaptions(4), 'Cap H,Cap G,Cap E,Cap F,Cap A,Cap B,Cap C,Cap D');
    end;

    // FieldRef.OptionCaption(), values with a Caption, three enumextensions in this file.
    [Test]
    procedure EnumOptionCaptions_Captions()
    begin
        Check(Captions(4), 'Cap H,Cap G,Cap E,Cap F,Cap A,Cap B,Cap C,Cap D');
    end;

    // FieldRef.OptionString(), three enumextensions in this file.
    [Test]
    procedure EnumOptionString_OneFile()
    begin
        Check(OptionText(2), 'V20,V5,V41,V40,V31,V30,V11,V10');
    end;

    // FieldRef.OptionString(), three enumextensions in three files.
    [Test]
    procedure EnumOptionString_Files()
    begin
        Check(OptionText(3), 'V20,V5,V23,V22,V33,V32,V13,V12');
    end;

    // OptionString of the virtual table Field, three enumextensions in this file.
    [Test]
    procedure EnumFieldTable_OneFile()
    begin
        Check(FieldTable(2), 'V20,V5,V41,V40,V31,V30,V11,V10');
    end;

    // OptionString of the virtual table Field, three enumextensions in three files.
    [Test]
    procedure EnumFieldTable_Files()
    begin
        Check(FieldTable(3), 'V20,V5,V23,V22,V33,V32,V13,V12');
    end;

    // The options of a page control, three enumextensions in this file.
    [Test]
    procedure EnumPageOptions_OneFile()
    var
        Card: TestPage "LT XLO Options Card";
        Options: List of [Text];
        i: Integer;
    begin
        Card.OpenEdit();
        for i := 1 to Card.OneFile.OptionCount() do
            Options.Add(Card.OneFile.GetOption(i));
        Card.Close();
        Check(JoinTexts(Options), 'V20,V5,V41,V40,V31,V30,V11,V10');
    end;

    // The options of a page control, three enumextensions in three files.
    [Test]
    procedure EnumPageOptions_Files()
    var
        Card: TestPage "LT XLO Options Card";
        Options: List of [Text];
        i: Integer;
    begin
        Card.OpenEdit();
        for i := 1 to Card.Files.OptionCount() do
            Options.Add(Card.Files.GetOption(i));
        Card.Close();
        Check(JoinTexts(Options), 'V20,V5,V23,V22,V33,V32,V13,V12');
    end;

    // Three tableextensions with keys in this file; P2 has two keys, the one with the higher field number first.
    [Test]
    procedure Keys_OneFile()
    begin
        CheckKeys(Database::"LT XLO One Keys", '7', '1,2,59559,59558,59557,59560,2000000000');
    end;

    // Three tableextensions with one key each in three files.
    [Test]
    procedure Keys_Files()
    begin
        CheckKeys(Database::"LT XLO Files Keys", '5', '1,59563,59561,59562,2000000000');
    end;

    // Three pageextensions in this file: OnOpenPage, OnClosePage, and OnBeforeValidate and OnAfterValidate of one control.
    [Test]
    procedure Pages_OneFile()
    var
        XloLog: Codeunit "LT XLO Log";
        Card: TestPage "LT XLO One Card";
    begin
        XloLog.Clean();
        Card.OpenEdit();
        Card.Amount.SetValue(7);
        Card.Close();
        CheckPage('P3;P1;P2;Base;', 'Base;P3;P1;P2;');
    end;

    // Three pageextensions in three files, the same triggers.
    [Test]
    procedure Pages_Files()
    var
        XloLog: Codeunit "LT XLO Log";
        Card: TestPage "LT XLO Files Card";
    begin
        XloLog.Clean();
        Card.OpenEdit();
        Card.Amount.SetValue(7);
        Card.Close();
        CheckPage('gamma;alpha;Beta;Base;', 'Base;gamma;alpha;Beta;');
    end;
}
