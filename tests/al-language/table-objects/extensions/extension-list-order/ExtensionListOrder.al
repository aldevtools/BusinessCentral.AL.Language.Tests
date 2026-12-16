// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/enum/enum-ordinals--method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-keyindex-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); own enums 59530 and 59534 with enumextensions 59531 to 59533 and 59535 to 59537; own tables 59538,
//   59539 and 59543 with tableextensions 59540 to 59542 and 59544 to 59546; own pages 59548 and 59552 with pageextensions 59549 to 59551 and 59553 to 59555;
//   log codeunit 59547; test codeunit 59556. The extensions of the _Files tests are in the files Beta.al, alpha.al and gamma.al of the folder files.
// local object: the objects themselves, their ids, their names and the files they are in are what the tests measure.
// Probe (AL Runner issue 10886): when several extensions of one app extend one enum, one table or one page, in which order does AL see the values of the enum
//   (Enum.Ordinals, Enum.Names, FieldRef.GetEnumValueOrdinal), the keys of the table (RecordRef.KeyIndex) and the triggers of the page extensions?
//   FieldIndexKeyOrder.al (corpus pull request 2321) and FieldIndexFolders.al (2336) measure the same for the fields of a table: the file, upper and lower case
//   alike, then the place in the file.
// Known from the corpus: the values of one enumextension come after those of the enum, both as declared (codeunit "LT CW Enum Ordinals"); the keys of one
//   tableextension come after those of the table and before $systemId (codeunit "LT Y82 Sec Tests", 2000000000 below); page extensions run after the page, by
//   object id where the id order is also the place in the file (codeunit "Probe Page Ext Base Members"). Triggers of table extensions: SaoOrderTests.al.
// The _OneFile tests have three extensions in this file, P1, P2 and P3 in the order of their place; the object id of P1 is higher than that of P3.
// Candidate rules, each with the result it gives.
// Enum_OneFile:
//   the place in the file                 20,5,31,30,11,10,41,40
//   the last one first                    20,5,41,40,11,10,31,30
//   the object id                         20,5,41,40,31,30,11,10
//   the name of the extension             20,5,11,10,41,40,31,30
//   the lowest ordinal of the extension   20,5,11,10,31,30,41,40
//   every ordinal, the enum included      5,10,11,20,30,31,40,41
// Enum_Files:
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
// PREDICTED, not confirmed by a green run:
//   Enum_ and Keys_: the first rule of each list, taken from the fields of a table. Weak: nothing measures it for values or keys.
//   EnumIndex_: GetEnumValueOrdinal and GetEnumValueName give the list of Ordinals() and Names(). Measured for one extension only.
//   Pages_: the object id, as for the triggers of table extensions. The cells so far do not tell it from the place in the file.
// Not measured: extensions of several apps, an extension of an object of another app, the options of a TestPage field.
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

table 59538 "LT XLO Values"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; OneFile; Enum "LT XLO One Enum") { }
        field(3; Files; Enum "LT XLO Files Enum") { }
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

    local procedure CheckValues(Ordinals: Text; Names: Text; ExpectedOrdinals: Text; ExpectedNames: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ordinals', Ordinals);
        Observer.Observe('names', Names);
        Observer.Expect('ordinals', ExpectedOrdinals);
        Observer.Expect('names', ExpectedNames);
        Observer.Verify();
    end;

    local procedure CheckIndex(FieldNo: Integer; ExpectedOrdinals: Text; ExpectedNames: Text)
    var
        RR: RecordRef;
        FR: FieldRef;
        Ordinals: List of [Integer];
        Names: List of [Text];
        i: Integer;
    begin
        RR.Open(Database::"LT XLO Values");
        FR := RR.Field(FieldNo);
        for i := 1 to FR.EnumValueCount() do begin
            Ordinals.Add(FR.GetEnumValueOrdinal(i));
            Names.Add(FR.GetEnumValueName(i));
        end;
        CheckValues(JoinNumbers(Ordinals), JoinTexts(Names), ExpectedOrdinals, ExpectedNames);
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

    // Three enumextensions in this file.
    [Test]
    procedure Enum_OneFile()
    begin
        CheckValues(JoinNumbers(Enum::"LT XLO One Enum".Ordinals()), JoinTexts(Enum::"LT XLO One Enum".Names()),
            '20,5,31,30,11,10,41,40', 'V20,V5,V31,V30,V11,V10,V41,V40');
    end;

    // Three enumextensions in three files; the name of one file starts with a capital letter.
    [Test]
    procedure Enum_Files()
    begin
        CheckValues(JoinNumbers(Enum::"LT XLO Files Enum".Ordinals()), JoinTexts(Enum::"LT XLO Files Enum".Names()),
            '20,5,33,32,13,12,23,22', 'V20,V5,V33,V32,V13,V12,V23,V22');
    end;

    // The enum of Enum_OneFile, read by index from a field.
    [Test]
    procedure EnumIndex_OneFile()
    begin
        CheckIndex(2, '20,5,31,30,11,10,41,40', 'V20,V5,V31,V30,V11,V10,V41,V40');
    end;

    // The enum of Enum_Files, read by index from a field.
    [Test]
    procedure EnumIndex_Files()
    begin
        CheckIndex(3, '20,5,33,32,13,12,23,22', 'V20,V5,V33,V32,V13,V12,V23,V22');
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
