// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT OC Row" (TranslatedOptionCaptionRowDa.al), "LT OC Base" (AL Language XApp C)
// Probe: al-runner issue 6924. The Base Application compares Format(xRec) <> Format(Rec) when an Item, Customer or Vendor is modified.
// Claim: Format of a whole record shows each Option field with the caption in force, the same text as Format of the field
//   (TranslatedOptionCaptionValuesDa.al): the target of the translation file under 1030, the en-US file under 1033 and under 1036 (no French
//   file); for a field of the table, one added or modified by an extension, and the same on a table of another app.
//   A TAB in the text is written as \t. In the event of a Modify from code xRec has the values of Rec, so the two texts are equal.
// Predicted, not measured yet: the values below follow from the merged tests of the fields.
// "FMT Row" tests: an enum field with an enum extension value, and a field whose Caption only an extension modifies (it keeps the
//   translation of its OptionCaption), in the same record. Measured on 28.5 in an app without an en-US translation file.
// BC versions: 27+

enum 87774 "FMT Color"
{
    Extensible = true;

    value(0; Red) { Caption = 'Enum Red'; }
    value(1; Green) { Caption = 'Enum Green'; }
}

enumextension 87775 "FMT Color Ext" extends "FMT Color"
{
    value(87775; Blue) { Caption = 'Enum Blue'; }
}

table 87774 "FMT Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { Caption = 'No.'; }
        field(2; Opt; Option) { OptionMembers = Aa,Bb; OptionCaption = 'Own One,Own Two'; }
        field(3; En; Enum "FMT Color") { }
        field(4; ModOpt; Option) { OptionMembers = Cc,Dd; OptionCaption = 'Mod One,Mod Two'; }
        field(5; ModCap; Option) { OptionMembers = Ee,Ff; OptionCaption = 'Cap One,Cap Two'; Caption = 'Orig Cap'; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 87775 "FMT Row Ext" extends "FMT Row"
{
    fields
    {
        field(87775; ExtOpt; Option) { OptionMembers = Gg,Hh; OptionCaption = 'Ext One,Ext Two'; DataClassification = SystemMetadata; }
        modify(ModOpt) { OptionCaption = 'Changed One,Changed Two'; }
        modify(ModCap) { Caption = 'Changed Cap'; }
    }
}

codeunit 87196 "LT OC Format Record"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure FillRow(var Rec: Record "LT OC Row"; Ordinal: Integer)
    begin
        Rec.Init();
        Rec.K := 1;
        Rec.Txt := 't';
        Rec.P := Ordinal;
        Rec.F := Ordinal * 2;
        Rec.Mo := Ordinal;
        Rec.B := Ordinal;
        Rec.No := Ordinal;
        Rec.Md := Ordinal;
        Rec.XP := Ordinal;
    end;

    local procedure FillBase(var Rec: Record "LT OC Base"; Ordinal: Integer)
    begin
        Rec.Init();
        Rec.K := 1;
        Rec.Txt := 't';
        Rec.P := Ordinal;
        Rec.Md := Ordinal;
        Rec.YP := Ordinal;
    end;

    local procedure JoinRow(Rec: Record "LT OC Row"): Text
    var
        Tab: Text[1];
    begin
        Tab[1] := 9;
        exit(Format(Rec.K) + Tab + Format(Rec.Txt) + Tab + Format(Rec.P) + Tab + Format(Rec.F) + Tab + Format(Rec.Mo) + Tab +
            Format(Rec.B) + Tab + Format(Rec.No) + Tab + Format(Rec.Md) + Tab + Format(Rec.XP));
    end;

    local procedure JoinBase(Rec: Record "LT OC Base"): Text
    var
        Tab: Text[1];
    begin
        Tab[1] := 9;
        exit(Format(Rec.K) + Tab + Format(Rec.Txt) + Tab + Format(Rec.P) + Tab + Format(Rec.Md) + Tab + Format(Rec.YP));
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('yes');
        exit('no');
    end;

    [Test]
    procedure FormatRecord_OwnTable_FirstMember_Danish()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        FillRow(Rec, 0);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\tda P Draft\tda F Draft\tda Mo A\tda B Draft\tDraft\tda MdMod Draft\tda XP Draft');
        Observer.Expect('recordref', '1\tt\tda P Draft\tda F Draft\tda Mo A\tda B Draft\tDraft\tda MdMod Draft\tda XP Draft');
        Observer.Expect('variant', '1\tt\tda P Draft\tda F Draft\tda Mo A\tda B Draft\tDraft\tda MdMod Draft\tda XP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OwnTable_SecondMember_Danish()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        FillRow(Rec, 1);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\tda P Posted\tClosed\tda Mo B\tPosted\tPosted\tda MdMod Posted\tda XP Posted');
        Observer.Expect('recordref', '1\tt\tda P Posted\tClosed\tda Mo B\tPosted\tPosted\tda MdMod Posted\tda XP Posted');
        Observer.Expect('variant', '1\tt\tda P Posted\tClosed\tda Mo B\tPosted\tPosted\tda MdMod Posted\tda XP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OwnTable_FirstMember_English()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        FillRow(Rec, 0);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\ten P Draft\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Expect('recordref', '1\tt\ten P Draft\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Expect('variant', '1\tt\ten P Draft\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OwnTable_SecondMember_English()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        FillRow(Rec, 1);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Expect('recordref', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Expect('variant', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OwnTable_FirstMember_French()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        FillRow(Rec, 0);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\ten P Draft\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Expect('recordref', '1\tt\ten P Draft\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Expect('variant', '1\tt\ten P Draft\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OwnTable_SecondMember_French()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        FillRow(Rec, 1);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Expect('recordref', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Expect('variant', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OtherAppTable_FirstMember_Danish()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Base";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        FillBase(Rec, 0);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\tNP Draft\tda NMdMod Draft\tda YP Draft');
        Observer.Expect('recordref', '1\tt\tNP Draft\tda NMdMod Draft\tda YP Draft');
        Observer.Expect('variant', '1\tt\tNP Draft\tda NMdMod Draft\tda YP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OtherAppTable_SecondMember_Danish()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Base";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        FillBase(Rec, 1);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\tNP Posted\tda NMdMod Posted\tda YP Posted');
        Observer.Expect('recordref', '1\tt\tNP Posted\tda NMdMod Posted\tda YP Posted');
        Observer.Expect('variant', '1\tt\tNP Posted\tda NMdMod Posted\tda YP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OtherAppTable_FirstMember_English()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Base";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        FillBase(Rec, 0);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\tNP Draft\ten NMdMod Draft\ten YP Draft');
        Observer.Expect('recordref', '1\tt\tNP Draft\ten NMdMod Draft\ten YP Draft');
        Observer.Expect('variant', '1\tt\tNP Draft\ten NMdMod Draft\ten YP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OtherAppTable_SecondMember_English()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Base";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        FillBase(Rec, 1);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\tNP Posted\ten NMdMod Posted\ten YP Posted');
        Observer.Expect('recordref', '1\tt\tNP Posted\ten NMdMod Posted\ten YP Posted');
        Observer.Expect('variant', '1\tt\tNP Posted\ten NMdMod Posted\ten YP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OtherAppTable_FirstMember_French()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Base";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        FillBase(Rec, 0);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\tNP Draft\ten NMdMod Draft\ten YP Draft');
        Observer.Expect('recordref', '1\tt\tNP Draft\ten NMdMod Draft\ten YP Draft');
        Observer.Expect('variant', '1\tt\tNP Draft\ten NMdMod Draft\ten YP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_OtherAppTable_SecondMember_French()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Base";
        RR: RecordRef;
        V: Variant;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        FillBase(Rec, 1);
        RR.GetTable(Rec);
        V := Rec;
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        GlobalLanguage(Original);
        Observer.Expect('record', '1\tt\tNP Posted\ten NMdMod Posted\ten YP Posted');
        Observer.Expect('recordref', '1\tt\tNP Posted\ten NMdMod Posted\ten YP Posted');
        Observer.Expect('variant', '1\tt\tNP Posted\ten NMdMod Posted\ten YP Posted');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_EqualsFormatOfEachField_Danish()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        Other: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        FillRow(Rec, 1);
        FillBase(Other, 1);
        Observer.Observe('own', YesNo(Format(Rec) = JoinRow(Rec)));
        Observer.Observe('otherapp', YesNo(Format(Other) = JoinBase(Other)));
        GlobalLanguage(Original);
        Observer.Expect('own', 'yes');
        Observer.Expect('otherapp', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure CompareRecordTexts_Danish()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        xCopy: Record "LT OC Row";
        Other: Record "LT OC Base";
        xOther: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        FillRow(Rec, 0);
        xCopy := Rec;
        FillBase(Other, 0);
        xOther := Other;
        Observer.Observe('copy', YesNo(Format(xCopy) <> Format(Rec)));
        Rec.XP := Rec.XP::Posted;
        Observer.Observe('extensionfield', YesNo(Format(xCopy) <> Format(Rec)));
        Observer.Observe('otherapp_copy', YesNo(Format(xOther) <> Format(Other)));
        Other.Md := Other.Md::Posted;
        Observer.Observe('otherapp_modifiedfield', YesNo(Format(xOther) <> Format(Other)));
        GlobalLanguage(Original);
        Observer.Expect('copy', 'no');
        Observer.Expect('extensionfield', 'yes');
        Observer.Expect('otherapp_copy', 'no');
        Observer.Expect('otherapp_modifiedfield', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure CompareInModifyEvent_Danish()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        Compare: Codeunit "LT OC Format Compare";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Rec.DeleteAll();
        FillRow(Rec, 0);
        Rec.Insert();
        BindSubscription(Compare);
        GlobalLanguage(1030);
        Rec.Modify();
        Observer.Observe('nochange', Compare.Texts());
        Rec.P := Rec.P::Posted;
        Rec.Modify();
        Observer.Observe('changed', Compare.Texts());
        UnbindSubscription(Compare);
        GlobalLanguage(Original);
        Observer.Expect('nochange', 'same|1\tt\tda P Draft\tda F Draft\tda Mo A\tda B Draft\tDraft\tda MdMod Draft\tda XP Draft');
        Observer.Expect('changed', 'same|1\tt\tda P Posted\tda F Draft\tda Mo A\tda B Draft\tDraft\tda MdMod Draft\tda XP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_EqualsFormatOfEachField_English()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        Other: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        FillRow(Rec, 1);
        FillBase(Other, 1);
        Observer.Observe('own', YesNo(Format(Rec) = JoinRow(Rec)));
        Observer.Observe('otherapp', YesNo(Format(Other) = JoinBase(Other)));
        GlobalLanguage(Original);
        Observer.Expect('own', 'yes');
        Observer.Expect('otherapp', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure CompareRecordTexts_English()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        xCopy: Record "LT OC Row";
        Other: Record "LT OC Base";
        xOther: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        FillRow(Rec, 0);
        xCopy := Rec;
        FillBase(Other, 0);
        xOther := Other;
        Observer.Observe('copy', YesNo(Format(xCopy) <> Format(Rec)));
        Rec.XP := Rec.XP::Posted;
        Observer.Observe('extensionfield', YesNo(Format(xCopy) <> Format(Rec)));
        Observer.Observe('otherapp_copy', YesNo(Format(xOther) <> Format(Other)));
        Other.Md := Other.Md::Posted;
        Observer.Observe('otherapp_modifiedfield', YesNo(Format(xOther) <> Format(Other)));
        GlobalLanguage(Original);
        Observer.Expect('copy', 'no');
        Observer.Expect('extensionfield', 'yes');
        Observer.Expect('otherapp_copy', 'no');
        Observer.Expect('otherapp_modifiedfield', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure CompareInModifyEvent_English()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        Compare: Codeunit "LT OC Format Compare";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Rec.DeleteAll();
        FillRow(Rec, 0);
        Rec.Insert();
        BindSubscription(Compare);
        GlobalLanguage(1033);
        Rec.Modify();
        Observer.Observe('nochange', Compare.Texts());
        Rec.P := Rec.P::Posted;
        Rec.Modify();
        Observer.Observe('changed', Compare.Texts());
        UnbindSubscription(Compare);
        GlobalLanguage(Original);
        Observer.Expect('nochange', 'same|1\tt\ten P Draft\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Expect('changed', 'same|1\tt\ten P Posted\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_EqualsFormatOfEachField_French()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        Other: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        FillRow(Rec, 1);
        FillBase(Other, 1);
        Observer.Observe('own', YesNo(Format(Rec) = JoinRow(Rec)));
        Observer.Observe('otherapp', YesNo(Format(Other) = JoinBase(Other)));
        GlobalLanguage(Original);
        Observer.Expect('own', 'yes');
        Observer.Expect('otherapp', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure CompareRecordTexts_French()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        xCopy: Record "LT OC Row";
        Other: Record "LT OC Base";
        xOther: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1036);
        FillRow(Rec, 0);
        xCopy := Rec;
        FillBase(Other, 0);
        xOther := Other;
        Observer.Observe('copy', YesNo(Format(xCopy) <> Format(Rec)));
        Rec.XP := Rec.XP::Posted;
        Observer.Observe('extensionfield', YesNo(Format(xCopy) <> Format(Rec)));
        Observer.Observe('otherapp_copy', YesNo(Format(xOther) <> Format(Other)));
        Other.Md := Other.Md::Posted;
        Observer.Observe('otherapp_modifiedfield', YesNo(Format(xOther) <> Format(Other)));
        GlobalLanguage(Original);
        Observer.Expect('copy', 'no');
        Observer.Expect('extensionfield', 'yes');
        Observer.Expect('otherapp_copy', 'no');
        Observer.Expect('otherapp_modifiedfield', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure CompareInModifyEvent_French()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        Compare: Codeunit "LT OC Format Compare";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Rec.DeleteAll();
        FillRow(Rec, 0);
        Rec.Insert();
        BindSubscription(Compare);
        GlobalLanguage(1036);
        Rec.Modify();
        Observer.Observe('nochange', Compare.Texts());
        Rec.P := Rec.P::Posted;
        Rec.Modify();
        Observer.Observe('changed', Compare.Texts());
        UnbindSubscription(Compare);
        GlobalLanguage(Original);
        Observer.Expect('nochange', 'same|1\tt\ten P Draft\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Expect('changed', 'same|1\tt\ten P Posted\ten F Draft\ten Mo A\ten B Draft\tDraft\ten MdMod Draft\ten XP Draft');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_LanguageSwitchedBetweenReads()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT OC Row";
        RR: RecordRef;
        V: Variant;
        Danish: Text;
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        FillRow(Rec, 1);
        RR.GetTable(Rec);
        V := Rec;
        Danish := Format(Rec);
        GlobalLanguage(1033);
        Observer.Observe('danish', Danish);
        Observer.Observe('record', Format(Rec));
        Observer.Observe('recordref', Format(RR));
        Observer.Observe('variant', Format(V));
        Observer.Observe('differs', YesNo(Danish <> Format(Rec)));
        GlobalLanguage(Original);
        Observer.Expect('danish', '1\tt\tda P Posted\tClosed\tda Mo B\tPosted\tPosted\tda MdMod Posted\tda XP Posted');
        Observer.Expect('record', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Expect('recordref', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Expect('variant', '1\tt\ten P Posted\tClosed\ten Mo B\tPosted\tPosted\ten MdMod Posted\ten XP Posted');
        Observer.Expect('differs', 'yes');
        Observer.Verify();
    end;

    local procedure ObserveFmtRow(Language: Integer; Ordinal: Integer; EnumOrdinal: Integer; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "FMT Row";
        Actual: Text;
        Original: Integer;
    begin
        Rec."No." := 'K1';
        Rec.Opt := Ordinal;
        Rec.En := Enum::"FMT Color".FromInteger(EnumOrdinal);
        Rec.ModOpt := Ordinal;
        Rec.ModCap := Ordinal;
        Rec.ExtOpt := Ordinal;
        Original := GlobalLanguage();
        GlobalLanguage(Language);
        Actual := Format(Rec);
        GlobalLanguage(Original);
        Observer.Observe('record', Actual);
        Observer.Expect('record', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_EnumAndCaptionModifiedField_FirstMember_Danish()
    begin
        ObserveFmtRow(1030, 0, 0, 'K1\tEgen Et\tEnum Roed\tSkiftet Et\tTitel Et\tUdv Et');
    end;

    [Test]
    procedure FormatRecord_EnumAndCaptionModifiedField_SecondMember_Danish()
    begin
        ObserveFmtRow(1030, 1, 87775, 'K1\tEgen To\tEnum Blaa\tSkiftet To\tTitel To\tUdv To');
    end;

    [Test]
    procedure FormatRecord_EnumAndCaptionModifiedField_FirstMember_English()
    begin
        ObserveFmtRow(1033, 0, 0, 'K1\tOwn One\tEnum Red\tChanged One\tCap One\tExt One');
    end;

    [Test]
    procedure FormatRecord_EnumAndCaptionModifiedField_SecondMember_English()
    begin
        ObserveFmtRow(1033, 1, 87775, 'K1\tOwn Two\tEnum Blue\tChanged Two\tCap Two\tExt Two');
    end;

    [Test]
    procedure FormatRecord_EnumAndCaptionModifiedField_SecondMember_French()
    begin
        ObserveFmtRow(1036, 1, 1, 'K1\tOwn Two\tEnum Green\tChanged Two\tCap Two\tExt Two');
    end;
}

codeunit 87197 "LT OC Format Compare"
{
    EventSubscriberInstance = Manual;

    var
        Seen: Text;

    procedure Texts(): Text
    begin
        exit(Seen);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT OC Row", OnAfterModifyEvent, '', false, false)]
    local procedure CompareOnAfterModify(var Rec: Record "LT OC Row"; var xRec: Record "LT OC Row")
    begin
        if Format(xRec) <> Format(Rec) then
            Seen := 'other|' + Format(Rec)
        else
            Seen := 'same|' + Format(Rec);
    end;
}
