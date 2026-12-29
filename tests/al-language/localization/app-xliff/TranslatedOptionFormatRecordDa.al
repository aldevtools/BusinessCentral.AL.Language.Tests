// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT OC Row" (TranslatedOptionCaptionRowDa.al), "LT OC Base" (AL Language XApp C)
// Probe: al-runner issue 6924. The Base Application compares Format(xRec) <> Format(Rec) when an Item, Customer or Vendor is modified.
// Claim: Format of a whole record shows each Option field with the caption in force, the same text as Format of the field
//   (TranslatedOptionCaptionValuesDa.al): the target of the translation file under 1030, the en-US file under 1033 and under 1036 (no French
//   file); for a field of the table, one added or modified by an extension, and the same on a table of another app.
//   A TAB in the text is written as \t. In the event of a Modify from code xRec has the values of Rec, so the two texts are equal.
// Results: measured on 27.5, 28.5 and 29.0, the same on all three.
// BC versions: 27+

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
    // CLAIM: under Danish (1030) Format of a record of the own table with the first member in each Option field shows the Danish captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under Danish (1030) Format of a record of the own table with the second member in each Option field shows the Danish captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under English (1033) Format of a record of the own table with the first member in each Option field shows the en-US captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under English (1033) Format of a record of the own table with the second member in each Option field shows the en-US captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under French (1036, no translation file) Format of a record of the own table with the first member in each Option field shows the en-US captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under French (1036, no translation file) Format of a record of the own table with the second member in each Option field shows the en-US captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under Danish (1030) Format of a record of a table of another app with the first member in each Option field shows the Danish captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under Danish (1030) Format of a record of a table of another app with the second member in each Option field shows the Danish captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under English (1033) Format of a record of a table of another app with the first member in each Option field shows the en-US captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under English (1033) Format of a record of a table of another app with the second member in each Option field shows the en-US captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under French (1036, no translation file) Format of a record of a table of another app with the first member in each Option field shows the en-US captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under French (1036, no translation file) Format of a record of a table of another app with the second member in each Option field shows the en-US captions where the field has a translation, the same through a RecordRef and a Variant.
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
    // CLAIM: under Danish (1030) Format of a record equals the TAB-joined Format of its fields, for the own table and the table of another app.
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
    // CLAIM: under Danish (1030) Format of a copy equals Format of the record until an Option field added or modified by an extension changes.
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
    // CLAIM: under Danish (1030) Format(xRec) equals Format(Rec) in OnAfterModifyEvent of a Modify from code, also after an Option field changed.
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
    // CLAIM: under English (1033) Format of a record equals the TAB-joined Format of its fields, for the own table and the table of another app.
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
    // CLAIM: under English (1033) Format of a copy equals Format of the record until an Option field added or modified by an extension changes.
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
    // CLAIM: under English (1033) Format(xRec) equals Format(Rec) in OnAfterModifyEvent of a Modify from code, also after an Option field changed.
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
    // CLAIM: under French (1036, no translation file) Format of a record equals the TAB-joined Format of its fields, for the own table and the table of another app.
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
    // CLAIM: under French (1036, no translation file) Format of a copy equals Format of the record until an Option field added or modified by an extension changes.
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
    // CLAIM: under French (1036, no translation file) Format(xRec) equals Format(Rec) in OnAfterModifyEvent of a Modify from code, also after an Option field changed.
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
    // CLAIM: a record filled under Danish and formatted again under English shows the en-US captions, also through the RecordRef and the Variant made under Danish; the text made under Danish keeps the Danish captions.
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
}

// local object: its subscriber to the OnAfterModifyEvent of "LT OC Row" is what CompareInModifyEvent_* measures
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
