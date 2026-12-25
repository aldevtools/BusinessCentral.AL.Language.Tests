// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-caption-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldcaption-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Modified (60506) and ALT Modified Ext (60499), the tableextension that
//   changes field 10's Caption through modify(...), leaves field 11 alone, and adds field
//   50000.
//   The caption tests of al-runner issue 8213 (at the end) use their own objects 88287-88295: tables, extensions and a page.
// BC versions: 27.0+
//
// CLAIM (the file's subject): a tableextension's `modify(<field>)` block CHANGES the existing
// field's declared properties on the extended table, and the changed value is what AL reads
// back. The corpus already pins what a tableextension ADDS — columns
// (TestTableExtCrossApp), keys and InitValue (TestTableExtKeysAndInitValue), OnValidate
// (TestTableExtFieldTestPageControl) — but nothing yet asks whether modify(...) does
// anything at all.
//
// The distinction matters because the two halves of a tableextension are not the same
// mechanism underneath: a field it ADDS is folded into the base table's own compiled
// metadata, while a property it MODIFIES is carried separately as a delta against that
// table. A consumer can implement the first and not the second, and every existing
// tableextension test in this corpus would still pass. So each test below is paired with a
// CONTROL ARM — an unmodified field of the same table, or the added field — which fails in
// the opposite direction if captions are simply broken.
//
// Caption is the property under test because AL permits very few properties in a table
// field's modify(...) at all — NotBlank, MinValue, MaxValue, Editable, DataClassification
// and most others are rejected at compile time (AL0246 / AL0294) in this position — and
// Caption is among the few that is both permitted and readable from AL.
//
// Written by agent stma-auto-2.
//
// Caption and CaptionML (al-runner issue 8213, the tests at the end): observed on a local BC 28.5 on Linux; the corpus CI measures them on
// 27.5, 28.5 and 29.0. Caption is the ENU entry of CaptionML. An extension replaces the languages it sets, whichever of the two properties
// the table and the extension use, and the other languages stay. Of several extensions of one app the highest object id stands, whatever
// their names and places in the file. A TableFilter and the error of a page control name the field by the same caption. OptionCaption and
// OptionCaptionML behave the same under GlobalLanguage 1033.

codeunit 60500 "TableExt Field Modify"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    // ── modify(...) changes the caption, via Record.FieldCaption ─────────────────────────

    [Test]
    procedure TableExtModify_FieldCaption_AnswersTheExtensionsCaption()
    // CLAIM: field 10 declares Caption = 'Original Overridden Caption' on the table and the
    // tableextension's modify(...) sets 'Extension Overridden Caption'. FieldCaption answers
    // the EXTENSION's value.
    var
        Modified: Record "ALT Modified";
    begin
        Assert.AreEqual(
          'Extension Overridden Caption', Modified.FieldCaption("Overridden Field"),
          'FieldCaption must answer the Caption the tableextension modify(...) declared, not the table''s own');
    end;

    [Test]
    procedure TableExtModify_FieldCaption_LeavesAnUnmodifiedFieldAlone()
    // CONTROL for the test above. Field 11 is declared by the same table and is NOT named by
    // any modify(...) block, so it must still answer the TABLE's caption. Without this arm a
    // consumer that returned the extension's caption for every field of the table would pass
    // the test above.
    var
        Modified: Record "ALT Modified";
    begin
        Assert.AreEqual(
          'Original Untouched Caption', Modified.FieldCaption("Untouched Field"),
          'a field no modify(...) names must keep the Caption its own table declared');
    end;

    [Test]
    procedure TableExtModify_FieldCaption_AddedFieldKeepsItsOwnCaption()
    // SECOND CONTROL: the field the SAME tableextension adds. An added field and a modified
    // field reach the table by different routes, so this arm distinguishes "the extension is
    // being read at all" from "the modify(...) half of it is being read".
    var
        Modified: Record "ALT Modified";
    begin
        Assert.AreEqual(
          'Added Field Caption', Modified.FieldCaption("Added Field"),
          'a field the tableextension ADDS must carry the Caption the extension declared for it');
    end;

    // ── The same claim through RecordRef/FieldRef ────────────────────────────────────────

    [Test]
    procedure TableExtModify_FieldRefCaption_AnswersTheExtensionsCaption()
    // CLAIM: the change is on the table's METADATA, not a property of the strongly-typed
    // Record wrapper — so the late-bound read answers it too. FieldRef.Caption reaches the
    // field metadata by a different path than Record.FieldCaption above.
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.Open(60506);
        FldRef := RecRef.Field(10);
        Assert.AreEqual(
          'Extension Overridden Caption', FldRef.Caption(),
          'FieldRef.Caption must answer the Caption the tableextension modify(...) declared');
    end;

    [Test]
    procedure TableExtModify_FieldRefCaption_LeavesAnUnmodifiedFieldAlone()
    // CONTROL for the FieldRef arm, same role as the Record control above.
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.Open(60506);
        FldRef := RecRef.Field(11);
        Assert.AreEqual(
          'Original Untouched Caption', FldRef.Caption(),
          'FieldRef.Caption on a field no modify(...) names must keep the table''s own Caption');
    end;

    // ── modify(...) changes only the property it names ───────────────────────────────────

    [Test]
    procedure TableExtModify_LeavesTheFieldsNameAndTypeIntact()
    // CLAIM: modify(...) changes the properties it lists and nothing else. The field keeps
    // its name, its number and its type — so the caption change above is a property change,
    // not the field being replaced. Asserted through FieldName (the name is NOT the caption
    // here, which is what makes this readable at all) and a round-tripped value.
    var
        Modified: Record "ALT Modified";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Assert.AreEqual(
          'Overridden Field', Modified.FieldName("Overridden Field"),
          'modify(...) must not change the field''s NAME');

        RecRef.Open(60506);
        FldRef := RecRef.Field(10);
        FldRef.Value := 'still a Text field';
        Assert.AreEqual(
          'still a Text field', Format(FldRef.Value),
          'modify(...) must leave the field''s TYPE assignable exactly as the table declared it');
    end;

    // ── Added by writer bs (corpus issue #668, items 81, 85, 100) ───────────────────────

    [Test]
    procedure TableExtModify_FieldTable_FieldCaption_AnswersTheExtensionsCaption()
    // CLAIM (issue #668 item 100): the virtual Field table reads the Caption a tableextension's modify(...) set, as FieldCaption and
    // FieldRef.Caption do above; the unmodified field keeps the table's Caption.
    var
        Observer: Codeunit "Probe Observer";
        FieldRec: Record Field;
    begin
        FieldRec.Get(60506, 10);
        Observer.Observe('field_table_caption_modified', FieldRec."Field Caption");
        FieldRec.Get(60506, 11);
        Observer.Observe('field_table_caption_untouched', FieldRec."Field Caption");
        Observer.Expect('field_table_caption_modified', 'Extension Overridden Caption');
        Observer.Expect('field_table_caption_untouched', 'Original Untouched Caption');
        Observer.Verify();
    end;

    [Test]
    procedure TableExt_CaptionProperty_TableCaptionAndMetadata()
    // CLAIM (issue #668 item 81): a tableextension may set Caption (it compiles on runtimes 16.1, 17.1 and 18.0). Which caption do
    // TableCaption, RecordRef.Caption and AllObjWithCaption answer for the extended table: the table's or the extension's?
    var
        Observer: Codeunit "Probe Observer";
        Base: Record "LT BS Base";
        RecRef: RecordRef;
        AllObj: Record AllObjWithCaption;
    begin
        Observer.Observe('table_caption', Base.TableCaption());
        RecRef.Open(Database::"LT BS Base");
        Observer.Observe('recordref_caption', RecRef.Caption());
        RecRef.Close();
        AllObj.Get(AllObj."Object Type"::Table, Database::"LT BS Base");
        Observer.Observe('allobj_table_caption', AllObj."Object Caption");
        AllObj.Get(AllObj."Object Type"::TableExtension, 83150);
        Observer.Observe('allobj_tableextension_caption', AllObj."Object Caption");
        Observer.Expect('table_caption', 'LT BS Ext Caption');
        Observer.Expect('recordref_caption', 'LT BS Ext Caption');
        Observer.Expect('allobj_table_caption', 'LT BS Ext Caption');
        Observer.Expect('allobj_tableextension_caption', 'LT BS Base Ext One');
        Observer.Verify();
    end;

    [Test]
    procedure TableExt_FieldNameLongerThan30_NameAndValue()
    // CLAIM (issue #668 item 85): a tableextension field named with 35 characters compiles with warning AL0468 only. The app publishes; what
    // do FieldName, FieldRef.Name and the Field table give, and does the column store and read a value?
    var
        Observer: Codeunit "Probe Observer";
        Base: Record "LT BS Base";
        FieldRec: Record Field;
        RecRef: RecordRef;
    begin
        Base.DeleteAll();
        Base.Init();
        Base.Id := 1;
        Base."LT BS Field Name Longer Than Thirty" := 42;
        Base.Insert();
        Base.Get(1);
        Observer.Observe('value', Format(Base."LT BS Field Name Longer Than Thirty"));
        Observer.Observe('field_name', Base.FieldName("LT BS Field Name Longer Than Thirty"));
        Observer.Observe('field_caption', Base.FieldCaption("LT BS Field Name Longer Than Thirty"));
        RecRef.GetTable(Base);
        Observer.Observe('fieldref_name', RecRef.Field(83150).Name());
        FieldRec.Get(Database::"LT BS Base", 83150);
        Observer.Observe('field_table_name', FieldRec.FieldName);
        Observer.Observe('field_table_name_length', Format(StrLen(FieldRec.FieldName)));
        Base.SetRange("LT BS Field Name Longer Than Thirty", 42);
        Observer.Observe('filter_count', Format(Base.Count()));
        Observer.Observe('get_filters', Base.GetFilters());
        Base.DeleteAll();
        Observer.Expect('value', '42');
        Observer.Expect('field_name', 'LT BS Field Name Longer Than Thirty');
        Observer.Expect('field_caption', 'LT BS Field Name Longer Than Thirty');
        Observer.Expect('fieldref_name', 'LT BS Field Name Longer Than Thirty');
        Observer.Expect('field_table_name', 'LT BS Field Name Longer Than T');
        Observer.Expect('field_table_name_length', '30');
        Observer.Expect('filter_count', '1');
        Observer.Expect('get_filters', 'LT BS Field Name Longer Than Thirty: 42');
        Observer.Verify();
    end;

    // ── Caption and CaptionML in modify(...) (al-runner issue 8213) ──────────────────────

    [Test]
    procedure TableExtModify_CaptionAndCaptionML_FieldCaption()
    // CLAIM: which caption a field shows when the table and one tableextension each set Caption or CaptionML (the cell name says what the
    // table sets, then what the extension sets), in FieldCaption and FieldRef.Caption, under GlobalLanguage 1033.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('captionThenML', CaptionsOf(Database::"TableExt Caption Row", 10));
        Observer.Observe('mlThenCaption', CaptionsOf(Database::"TableExt Caption Row", 11));
        Observer.Observe('mlThenML', CaptionsOf(Database::"TableExt Caption Row", 12));
        Observer.Observe('deuOnly', CaptionsOf(Database::"TableExt Caption Row", 13));
        Observer.Observe('captionThenCaption', CaptionsOf(Database::"TableExt Caption Row", 14));
        Observer.Observe('captionThenDeu', CaptionsOf(Database::"TableExt Caption Row", 15));
        Observer.Observe('mlThenDeu', CaptionsOf(Database::"TableExt Caption Row", 16));
        Observer.Observe('bothLanguagesThenDeu', CaptionsOf(Database::"TableExt Caption Row", 17));
        Observer.Observe('bothLanguagesThenEnu', CaptionsOf(Database::"TableExt Caption Row", 18));
        Observer.Observe('bothLanguagesThenCaption', CaptionsOf(Database::"TableExt Caption Row", 19));
        Observer.Observe('deuThenCaption', CaptionsOf(Database::"TableExt Caption Row", 20));
        Observer.Observe('deuThenEnu', CaptionsOf(Database::"TableExt Caption Row", 21));
        Observer.Observe('noneThenCaption', CaptionsOf(Database::"TableExt Caption Row", 22));
        Observer.Observe('noneThenML', CaptionsOf(Database::"TableExt Caption Row", 23));
        Observer.Observe('noneThenDeu', CaptionsOf(Database::"TableExt Caption Row", 24));
        Observer.Observe('captionThenBoth', CaptionsOf(Database::"TableExt Caption Row", 25));
        Observer.Observe('mlOnly', CaptionsOf(Database::"TableExt Caption Row", 26));
        Observer.Observe('bothLanguagesOnly', CaptionsOf(Database::"TableExt Caption Row", 27));
        Observer.Expect('captionThenML', 'Ext ML 10 | Ext ML 10');
        Observer.Expect('mlThenCaption', 'Ext 11 | Ext 11');
        Observer.Expect('mlThenML', 'Ext ML 12 | Ext ML 12');
        Observer.Expect('deuOnly', 'Cell 13 | Cell 13');
        Observer.Expect('captionThenCaption', 'Ext 14 | Ext 14');
        Observer.Expect('captionThenDeu', 'Base 15 | Base 15');
        Observer.Expect('mlThenDeu', 'Base ML 16 | Base ML 16');
        Observer.Expect('bothLanguagesThenDeu', 'Base ML 17 | Base ML 17');
        Observer.Expect('bothLanguagesThenEnu', 'Ext ML 18 | Ext ML 18');
        Observer.Expect('bothLanguagesThenCaption', 'Ext 19 | Ext 19');
        Observer.Expect('deuThenCaption', 'Ext 20 | Ext 20');
        Observer.Expect('deuThenEnu', 'Ext ML 21 | Ext ML 21');
        Observer.Expect('noneThenCaption', 'Ext 22 | Ext 22');
        Observer.Expect('noneThenML', 'Ext ML 23 | Ext ML 23');
        Observer.Expect('noneThenDeu', 'Cell 24 | Cell 24');
        Observer.Expect('captionThenBoth', 'Ext ML 25 | Ext ML 25');
        Observer.Expect('mlOnly', 'Base ML 26 | Base ML 26');
        Observer.Expect('bothLanguagesOnly', 'Base ML 27 | Base ML 27');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionAndCaptionML_FieldTable()
    // CLAIM: the Field Caption column of the Field table for the same fields (those with an ENU caption), under GlobalLanguage 1033.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('captionThenML', FieldTableCaption(Database::"TableExt Caption Row", 10));
        Observer.Observe('mlThenCaption', FieldTableCaption(Database::"TableExt Caption Row", 11));
        Observer.Observe('mlThenML', FieldTableCaption(Database::"TableExt Caption Row", 12));
        Observer.Observe('captionThenCaption', FieldTableCaption(Database::"TableExt Caption Row", 14));
        Observer.Observe('captionThenDeu', FieldTableCaption(Database::"TableExt Caption Row", 15));
        Observer.Observe('mlThenDeu', FieldTableCaption(Database::"TableExt Caption Row", 16));
        Observer.Observe('bothLanguagesThenDeu', FieldTableCaption(Database::"TableExt Caption Row", 17));
        Observer.Observe('bothLanguagesThenEnu', FieldTableCaption(Database::"TableExt Caption Row", 18));
        Observer.Observe('bothLanguagesThenCaption', FieldTableCaption(Database::"TableExt Caption Row", 19));
        Observer.Observe('deuThenCaption', FieldTableCaption(Database::"TableExt Caption Row", 20));
        Observer.Observe('deuThenEnu', FieldTableCaption(Database::"TableExt Caption Row", 21));
        Observer.Observe('noneThenCaption', FieldTableCaption(Database::"TableExt Caption Row", 22));
        Observer.Observe('noneThenML', FieldTableCaption(Database::"TableExt Caption Row", 23));
        Observer.Observe('captionThenBoth', FieldTableCaption(Database::"TableExt Caption Row", 25));
        Observer.Observe('mlOnly', FieldTableCaption(Database::"TableExt Caption Row", 26));
        Observer.Observe('bothLanguagesOnly', FieldTableCaption(Database::"TableExt Caption Row", 27));
        Observer.Expect('captionThenML', 'Ext ML 10');
        Observer.Expect('mlThenCaption', 'Ext 11');
        Observer.Expect('mlThenML', 'Ext ML 12');
        Observer.Expect('captionThenCaption', 'Ext 14');
        Observer.Expect('captionThenDeu', 'Base 15');
        Observer.Expect('mlThenDeu', 'Base ML 16');
        Observer.Expect('bothLanguagesThenDeu', 'Base ML 17');
        Observer.Expect('bothLanguagesThenEnu', 'Ext ML 18');
        Observer.Expect('bothLanguagesThenCaption', 'Ext 19');
        Observer.Expect('deuThenCaption', 'Ext 20');
        Observer.Expect('deuThenEnu', 'Ext ML 21');
        Observer.Expect('noneThenCaption', 'Ext 22');
        Observer.Expect('noneThenML', 'Ext ML 23');
        Observer.Expect('captionThenBoth', 'Ext ML 25');
        Observer.Expect('mlOnly', 'Base ML 26');
        Observer.Expect('bothLanguagesOnly', 'Base ML 27');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionAndCaptionML_ErrorTexts()
    // CLAIM: the name of the same fields in the error of SetFilter with '..' and in the error of TestField.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('captionThenML', NamesInErrors(Database::"TableExt Caption Row", 10));
        Observer.Observe('mlThenCaption', NamesInErrors(Database::"TableExt Caption Row", 11));
        Observer.Observe('mlThenML', NamesInErrors(Database::"TableExt Caption Row", 12));
        Observer.Observe('deuOnly', NamesInErrors(Database::"TableExt Caption Row", 13));
        Observer.Observe('captionThenCaption', NamesInErrors(Database::"TableExt Caption Row", 14));
        Observer.Observe('captionThenDeu', NamesInErrors(Database::"TableExt Caption Row", 15));
        Observer.Observe('mlThenDeu', NamesInErrors(Database::"TableExt Caption Row", 16));
        Observer.Observe('bothLanguagesThenDeu', NamesInErrors(Database::"TableExt Caption Row", 17));
        Observer.Observe('bothLanguagesThenEnu', NamesInErrors(Database::"TableExt Caption Row", 18));
        Observer.Observe('bothLanguagesThenCaption', NamesInErrors(Database::"TableExt Caption Row", 19));
        Observer.Observe('deuThenCaption', NamesInErrors(Database::"TableExt Caption Row", 20));
        Observer.Observe('deuThenEnu', NamesInErrors(Database::"TableExt Caption Row", 21));
        Observer.Observe('noneThenCaption', NamesInErrors(Database::"TableExt Caption Row", 22));
        Observer.Observe('noneThenML', NamesInErrors(Database::"TableExt Caption Row", 23));
        Observer.Observe('noneThenDeu', NamesInErrors(Database::"TableExt Caption Row", 24));
        Observer.Observe('captionThenBoth', NamesInErrors(Database::"TableExt Caption Row", 25));
        Observer.Observe('mlOnly', NamesInErrors(Database::"TableExt Caption Row", 26));
        Observer.Observe('bothLanguagesOnly', NamesInErrors(Database::"TableExt Caption Row", 27));
        Observer.Expect('captionThenML', 'Ext ML 10 | Ext ML 10');
        Observer.Expect('mlThenCaption', 'Ext 11 | Ext 11');
        Observer.Expect('mlThenML', 'Ext ML 12 | Ext ML 12');
        Observer.Expect('deuOnly', 'Cell 13 | Cell 13');
        Observer.Expect('captionThenCaption', 'Ext 14 | Ext 14');
        Observer.Expect('captionThenDeu', 'Base 15 | Base 15');
        Observer.Expect('mlThenDeu', 'Base ML 16 | Base ML 16');
        Observer.Expect('bothLanguagesThenDeu', 'Base ML 17 | Base ML 17');
        Observer.Expect('bothLanguagesThenEnu', 'Ext ML 18 | Ext ML 18');
        Observer.Expect('bothLanguagesThenCaption', 'Ext 19 | Ext 19');
        Observer.Expect('deuThenCaption', 'Ext 20 | Ext 20');
        Observer.Expect('deuThenEnu', 'Ext ML 21 | Ext ML 21');
        Observer.Expect('noneThenCaption', 'Ext 22 | Ext 22');
        Observer.Expect('noneThenML', 'Ext ML 23 | Ext ML 23');
        Observer.Expect('noneThenDeu', 'Cell 24 | Cell 24');
        Observer.Expect('captionThenBoth', 'Ext ML 25 | Ext ML 25');
        Observer.Expect('mlOnly', 'Base ML 26 | Base ML 26');
        Observer.Expect('bothLanguagesOnly', 'Base ML 27 | Base ML 27');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionAndCaptionML_German()
    // CLAIM: FieldCaption and FieldRef.Caption of the same fields under GlobalLanguage 1031.
    var
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('captionThenML', CaptionsOf(Database::"TableExt Caption Row", 10));
        Observer.Observe('mlThenCaption', CaptionsOf(Database::"TableExt Caption Row", 11));
        Observer.Observe('mlThenML', CaptionsOf(Database::"TableExt Caption Row", 12));
        Observer.Observe('deuOnly', CaptionsOf(Database::"TableExt Caption Row", 13));
        Observer.Observe('captionThenCaption', CaptionsOf(Database::"TableExt Caption Row", 14));
        Observer.Observe('captionThenDeu', CaptionsOf(Database::"TableExt Caption Row", 15));
        Observer.Observe('mlThenDeu', CaptionsOf(Database::"TableExt Caption Row", 16));
        Observer.Observe('bothLanguagesThenDeu', CaptionsOf(Database::"TableExt Caption Row", 17));
        Observer.Observe('bothLanguagesThenEnu', CaptionsOf(Database::"TableExt Caption Row", 18));
        Observer.Observe('bothLanguagesThenCaption', CaptionsOf(Database::"TableExt Caption Row", 19));
        Observer.Observe('deuThenCaption', CaptionsOf(Database::"TableExt Caption Row", 20));
        Observer.Observe('deuThenEnu', CaptionsOf(Database::"TableExt Caption Row", 21));
        Observer.Observe('noneThenCaption', CaptionsOf(Database::"TableExt Caption Row", 22));
        Observer.Observe('noneThenML', CaptionsOf(Database::"TableExt Caption Row", 23));
        Observer.Observe('noneThenDeu', CaptionsOf(Database::"TableExt Caption Row", 24));
        Observer.Observe('captionThenBoth', CaptionsOf(Database::"TableExt Caption Row", 25));
        Observer.Observe('mlOnly', CaptionsOf(Database::"TableExt Caption Row", 26));
        Observer.Observe('bothLanguagesOnly', CaptionsOf(Database::"TableExt Caption Row", 27));
        GlobalLanguage(Language);
        Observer.Expect('captionThenML', 'Ext ML 10 | Ext ML 10');
        Observer.Expect('mlThenCaption', 'Ext 11 | Ext 11');
        Observer.Expect('mlThenML', 'Ext ML 12 | Ext ML 12');
        Observer.Expect('deuOnly', 'Basis 13 | Basis 13');
        Observer.Expect('captionThenCaption', 'Ext 14 | Ext 14');
        Observer.Expect('captionThenDeu', 'Erw 15 | Erw 15');
        Observer.Expect('mlThenDeu', 'Erw 16 | Erw 16');
        Observer.Expect('bothLanguagesThenDeu', 'Erw 17 | Erw 17');
        Observer.Expect('bothLanguagesThenEnu', 'Basis 18 | Basis 18');
        Observer.Expect('bothLanguagesThenCaption', 'Basis 19 | Basis 19');
        Observer.Expect('deuThenCaption', 'Basis 20 | Basis 20');
        Observer.Expect('deuThenEnu', 'Basis 21 | Basis 21');
        Observer.Expect('noneThenCaption', 'Ext 22 | Ext 22');
        Observer.Expect('noneThenML', 'Ext ML 23 | Ext ML 23');
        Observer.Expect('noneThenDeu', 'Erw 24 | Erw 24');
        Observer.Expect('captionThenBoth', 'Erw 25 | Erw 25');
        Observer.Expect('mlOnly', 'Base ML 26 | Base ML 26');
        Observer.Expect('bothLanguagesOnly', 'Basis 27 | Basis 27');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionAndCaptionML_PageControl()
    // CLAIM: the caption a page control without one of its own shows for the same fields.
    var
        Card: TestPage "TableExt Caption Card";
        Observer: Codeunit "Probe Observer";
    begin
        Card.OpenView();
        Observer.Observe('captionThenML', Card.Cell10.Caption());
        Observer.Observe('mlThenCaption', Card.Cell11.Caption());
        Observer.Observe('mlThenML', Card.Cell12.Caption());
        Observer.Observe('captionThenCaption', Card.Cell14.Caption());
        Observer.Observe('captionThenDeu', Card.Cell15.Caption());
        Observer.Observe('mlThenDeu', Card.Cell16.Caption());
        Observer.Observe('bothLanguagesThenDeu', Card.Cell17.Caption());
        Observer.Observe('bothLanguagesThenEnu', Card.Cell18.Caption());
        Observer.Observe('bothLanguagesThenCaption', Card.Cell19.Caption());
        Observer.Observe('deuThenCaption', Card.Cell20.Caption());
        Observer.Observe('deuThenEnu', Card.Cell21.Caption());
        Observer.Observe('noneThenCaption', Card.Cell22.Caption());
        Observer.Observe('noneThenML', Card.Cell23.Caption());
        Observer.Observe('captionThenBoth', Card.Cell25.Caption());
        Observer.Observe('mlOnly', Card.Cell26.Caption());
        Observer.Observe('bothLanguagesOnly', Card.Cell27.Caption());
        Card.Close();
        Observer.Expect('captionThenML', 'Ext ML 10');
        Observer.Expect('mlThenCaption', 'Ext 11');
        Observer.Expect('mlThenML', 'Ext ML 12');
        Observer.Expect('captionThenCaption', 'Ext 14');
        Observer.Expect('captionThenDeu', 'Base 15');
        Observer.Expect('mlThenDeu', 'Base ML 16');
        Observer.Expect('bothLanguagesThenDeu', 'Base ML 17');
        Observer.Expect('bothLanguagesThenEnu', 'Ext ML 18');
        Observer.Expect('bothLanguagesThenCaption', 'Ext 19');
        Observer.Expect('deuThenCaption', 'Ext 20');
        Observer.Expect('deuThenEnu', 'Ext ML 21');
        Observer.Expect('noneThenCaption', 'Ext 22');
        Observer.Expect('noneThenML', 'Ext ML 23');
        Observer.Expect('captionThenBoth', 'Ext ML 25');
        Observer.Expect('mlOnly', 'Base ML 26');
        Observer.Expect('bothLanguagesOnly', 'Base ML 27');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionMLWithoutEnu_FieldTableAndPageControl()
    // CLAIM: a field whose captions have no ENU entry, in the Field table and on a page control, under GlobalLanguage 1033.
    var
        Card: TestPage "TableExt Caption Card";
        Observer: Codeunit "Probe Observer";
    begin
        Card.OpenView();
        Observer.Observe('deuOnly', FieldTableCaption(Database::"TableExt Caption Row", 13) + ' | ' + Card.Cell13.Caption());
        Observer.Observe('noneThenDeu', FieldTableCaption(Database::"TableExt Caption Row", 24) + ' | ' + Card.Cell24.Caption());
        Card.Close();
        Observer.Expect('deuOnly', 'Cell 13 | Cell13');
        Observer.Expect('noneThenDeu', 'Cell 24 | Cell 24');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_OptionCaptionAndOptionCaptionML()
    // CLAIM: which member captions an Option field shows when the table and the extension each set OptionCaption or OptionCaptionML, and
    // when several extensions set one of them.
    var
        Row: Record "TableExt Caption Row";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        RecRef.GetTable(Row);
        Observer.Observe('optionCaptionThenML', Format(Row."Option 1") + ' | ' + RecRef.Field(40).OptionCaption());
        Observer.Observe('optionMLThenCaption', Format(Row."Option 2") + ' | ' + RecRef.Field(41).OptionCaption());
        Observer.Observe('optionMLThenML', Format(Row."Option 3") + ' | ' + RecRef.Field(42).OptionCaption());
        Observer.Observe('severalExtensionsTwoA', MemberCaptions(Database::"TableExt Caption Two A", 20));
        Observer.Observe('severalExtensionsTwoB', MemberCaptions(Database::"TableExt Caption Two B", 20));
        Observer.Observe('severalExtensionsThree', MemberCaptions(Database::"TableExt Caption Three", 20));
        Observer.Expect('optionCaptionThenML', 'ExtA | ExtA,ExtB');
        Observer.Expect('optionMLThenCaption', 'ExtA | ExtA,ExtB');
        Observer.Expect('optionMLThenML', 'ExtA | ExtA,ExtB');
        Observer.Expect('severalExtensionsTwoA', 'Ext 88290 A,Ext 88290 B');
        Observer.Expect('severalExtensionsTwoB', 'Ext 88292 A,Ext 88292 B');
        Observer.Expect('severalExtensionsThree', 'Ext 88295 A,Ext 88295 B');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionAndCaptionML_TableFilter()
    // CLAIM: the field caption a TableFilter shows after Evaluate with the field's name, under GlobalLanguage 1033.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('captionThenML', CaptionInTableFilter(10));
        Observer.Observe('mlThenCaption', CaptionInTableFilter(11));
        Observer.Observe('mlThenML', CaptionInTableFilter(12));
        Observer.Observe('deuOnly', CaptionInTableFilter(13));
        Observer.Observe('captionThenCaption', CaptionInTableFilter(14));
        Observer.Observe('captionThenDeu', CaptionInTableFilter(15));
        Observer.Observe('mlThenDeu', CaptionInTableFilter(16));
        Observer.Observe('bothLanguagesThenDeu', CaptionInTableFilter(17));
        Observer.Observe('bothLanguagesThenEnu', CaptionInTableFilter(18));
        Observer.Observe('bothLanguagesThenCaption', CaptionInTableFilter(19));
        Observer.Observe('deuThenCaption', CaptionInTableFilter(20));
        Observer.Observe('deuThenEnu', CaptionInTableFilter(21));
        Observer.Observe('noneThenCaption', CaptionInTableFilter(22));
        Observer.Observe('noneThenML', CaptionInTableFilter(23));
        Observer.Observe('noneThenDeu', CaptionInTableFilter(24));
        Observer.Observe('captionThenBoth', CaptionInTableFilter(25));
        Observer.Observe('mlOnly', CaptionInTableFilter(26));
        Observer.Observe('bothLanguagesOnly', CaptionInTableFilter(27));
        Observer.Expect('captionThenML', 'TableExt Caption Row: Ext ML 10=A');
        Observer.Expect('mlThenCaption', 'TableExt Caption Row: Ext 11=A');
        Observer.Expect('mlThenML', 'TableExt Caption Row: Ext ML 12=A');
        Observer.Expect('deuOnly', 'TableExt Caption Row: Cell 13=A');
        Observer.Expect('captionThenCaption', 'TableExt Caption Row: Ext 14=A');
        Observer.Expect('captionThenDeu', 'TableExt Caption Row: Base 15=A');
        Observer.Expect('mlThenDeu', 'TableExt Caption Row: Base ML 16=A');
        Observer.Expect('bothLanguagesThenDeu', 'TableExt Caption Row: Base ML 17=A');
        Observer.Expect('bothLanguagesThenEnu', 'TableExt Caption Row: Ext ML 18=A');
        Observer.Expect('bothLanguagesThenCaption', 'TableExt Caption Row: Ext 19=A');
        Observer.Expect('deuThenCaption', 'TableExt Caption Row: Ext 20=A');
        Observer.Expect('deuThenEnu', 'TableExt Caption Row: Ext ML 21=A');
        Observer.Expect('noneThenCaption', 'TableExt Caption Row: Ext 22=A');
        Observer.Expect('noneThenML', 'TableExt Caption Row: Ext ML 23=A');
        Observer.Expect('noneThenDeu', 'TableExt Caption Row: Cell 24=A');
        Observer.Expect('captionThenBoth', 'TableExt Caption Row: Ext ML 25=A');
        Observer.Expect('mlOnly', 'TableExt Caption Row: Base ML 26=A');
        Observer.Expect('bothLanguagesOnly', 'TableExt Caption Row: Base ML 27=A');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionAndCaptionML_TableFilterGerman()
    // CLAIM: the same under GlobalLanguage 1031.
    var
        Language: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        Language := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('captionThenML', CaptionInTableFilter(10));
        Observer.Observe('mlThenCaption', CaptionInTableFilter(11));
        Observer.Observe('mlThenML', CaptionInTableFilter(12));
        Observer.Observe('deuOnly', CaptionInTableFilter(13));
        Observer.Observe('captionThenCaption', CaptionInTableFilter(14));
        Observer.Observe('captionThenDeu', CaptionInTableFilter(15));
        Observer.Observe('mlThenDeu', CaptionInTableFilter(16));
        Observer.Observe('bothLanguagesThenDeu', CaptionInTableFilter(17));
        Observer.Observe('bothLanguagesThenEnu', CaptionInTableFilter(18));
        Observer.Observe('bothLanguagesThenCaption', CaptionInTableFilter(19));
        Observer.Observe('deuThenCaption', CaptionInTableFilter(20));
        Observer.Observe('deuThenEnu', CaptionInTableFilter(21));
        Observer.Observe('noneThenCaption', CaptionInTableFilter(22));
        Observer.Observe('noneThenML', CaptionInTableFilter(23));
        Observer.Observe('noneThenDeu', CaptionInTableFilter(24));
        Observer.Observe('captionThenBoth', CaptionInTableFilter(25));
        Observer.Observe('mlOnly', CaptionInTableFilter(26));
        Observer.Observe('bothLanguagesOnly', CaptionInTableFilter(27));
        GlobalLanguage(Language);
        Observer.Expect('captionThenML', 'TableExt Caption Row: Ext ML 10=A');
        Observer.Expect('mlThenCaption', 'TableExt Caption Row: Ext 11=A');
        Observer.Expect('mlThenML', 'TableExt Caption Row: Ext ML 12=A');
        Observer.Expect('deuOnly', 'TableExt Caption Row: Basis 13=A');
        Observer.Expect('captionThenCaption', 'TableExt Caption Row: Ext 14=A');
        Observer.Expect('captionThenDeu', 'TableExt Caption Row: Erw 15=A');
        Observer.Expect('mlThenDeu', 'TableExt Caption Row: Erw 16=A');
        Observer.Expect('bothLanguagesThenDeu', 'TableExt Caption Row: Erw 17=A');
        Observer.Expect('bothLanguagesThenEnu', 'TableExt Caption Row: Basis 18=A');
        Observer.Expect('bothLanguagesThenCaption', 'TableExt Caption Row: Basis 19=A');
        Observer.Expect('deuThenCaption', 'TableExt Caption Row: Basis 20=A');
        Observer.Expect('deuThenEnu', 'TableExt Caption Row: Basis 21=A');
        Observer.Expect('noneThenCaption', 'TableExt Caption Row: Ext 22=A');
        Observer.Expect('noneThenML', 'TableExt Caption Row: Ext ML 23=A');
        Observer.Expect('noneThenDeu', 'TableExt Caption Row: Erw 24=A');
        Observer.Expect('captionThenBoth', 'TableExt Caption Row: Erw 25=A');
        Observer.Expect('mlOnly', 'TableExt Caption Row: Base ML 26=A');
        Observer.Expect('bothLanguagesOnly', 'TableExt Caption Row: Basis 27=A');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionAndCaptionML_PageErrorText()
    // CLAIM: the caption in the error of an Integer page control that takes a text, for the same properties on Integer fields.
    var
        Card: TestPage "TableExt Caption Card";
        Observer: Codeunit "Probe Observer";
    begin
        Card.OpenNew();
        asserterror Card.Number50.SetValue('abc');
        Observer.Observe('captionThenML', GetLastErrorText());
        asserterror Card.Number51.SetValue('abc');
        Observer.Observe('mlThenCaption', GetLastErrorText());
        asserterror Card.Number52.SetValue('abc');
        Observer.Observe('captionThenDeu', GetLastErrorText());
        asserterror Card.Number53.SetValue('abc');
        Observer.Observe('mlOnly', GetLastErrorText());
        asserterror Card.Number54.SetValue('abc');
        Observer.Observe('bothLanguagesOnly', GetLastErrorText());
        Card.Close();
        Observer.Expect('captionThenML', 'Validation error for Field: Number50,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Ext ML 50''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('mlThenCaption', 'Validation error for Field: Number51,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Ext 51''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('captionThenDeu', 'Validation error for Field: Number52,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Base 52''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('mlOnly', 'Validation error for Field: Number53,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Base ML 53''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Expect('bothLanguagesOnly', 'Validation error for Field: Number54,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Base ML 54''. The value "abc" can''t be evaluated into type Integer. (Select Refresh to discard errors)''');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionOfSeveralExtensions_TwoA()
    // CLAIM: which extension's caption stands when several of one app change the same field. The extensions in file order: 88290 'TX Cap A Alpha'; 88289 'TX Cap A Zulu'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('captionCaption', CaptionsOf(Database::"TableExt Caption Two A", 10) + ' | ' + FieldTableCaption(Database::"TableExt Caption Two A", 10) + ' | ' + NamesInErrors(Database::"TableExt Caption Two A", 10));
        Observer.Observe('captionML', CaptionsOf(Database::"TableExt Caption Two A", 11) + ' | ' + FieldTableCaption(Database::"TableExt Caption Two A", 11) + ' | ' + NamesInErrors(Database::"TableExt Caption Two A", 11));
        Observer.Observe('mlCaption', CaptionsOf(Database::"TableExt Caption Two A", 12) + ' | ' + FieldTableCaption(Database::"TableExt Caption Two A", 12) + ' | ' + NamesInErrors(Database::"TableExt Caption Two A", 12));
        Observer.Observe('mlML', CaptionsOf(Database::"TableExt Caption Two A", 13) + ' | ' + FieldTableCaption(Database::"TableExt Caption Two A", 13) + ' | ' + NamesInErrors(Database::"TableExt Caption Two A", 13));
        Observer.Expect('captionCaption', 'Ext 88290 Cell 10 | Ext 88290 Cell 10 | Ext 88290 Cell 10 | Ext 88290 Cell 10 | Ext 88290 Cell 10');
        Observer.Expect('captionML', 'Ext 88290 Cell 11 | Ext 88290 Cell 11 | Ext 88290 Cell 11 | Ext 88290 Cell 11 | Ext 88290 Cell 11');
        Observer.Expect('mlCaption', 'Ext 88290 Cell 12 | Ext 88290 Cell 12 | Ext 88290 Cell 12 | Ext 88290 Cell 12 | Ext 88290 Cell 12');
        Observer.Expect('mlML', 'Ext 88290 Cell 13 | Ext 88290 Cell 13 | Ext 88290 Cell 13 | Ext 88290 Cell 13 | Ext 88290 Cell 13');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionOfSeveralExtensions_TwoB()
    // CLAIM: which extension's caption stands when several of one app change the same field. The extensions in file order: 88291 'TX Cap B Alpha'; 88292 'TX Cap B Zulu'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('captionCaption', CaptionsOf(Database::"TableExt Caption Two B", 10) + ' | ' + FieldTableCaption(Database::"TableExt Caption Two B", 10) + ' | ' + NamesInErrors(Database::"TableExt Caption Two B", 10));
        Observer.Observe('captionML', CaptionsOf(Database::"TableExt Caption Two B", 11) + ' | ' + FieldTableCaption(Database::"TableExt Caption Two B", 11) + ' | ' + NamesInErrors(Database::"TableExt Caption Two B", 11));
        Observer.Observe('mlCaption', CaptionsOf(Database::"TableExt Caption Two B", 12) + ' | ' + FieldTableCaption(Database::"TableExt Caption Two B", 12) + ' | ' + NamesInErrors(Database::"TableExt Caption Two B", 12));
        Observer.Observe('mlML', CaptionsOf(Database::"TableExt Caption Two B", 13) + ' | ' + FieldTableCaption(Database::"TableExt Caption Two B", 13) + ' | ' + NamesInErrors(Database::"TableExt Caption Two B", 13));
        Observer.Expect('captionCaption', 'Ext 88292 Cell 10 | Ext 88292 Cell 10 | Ext 88292 Cell 10 | Ext 88292 Cell 10 | Ext 88292 Cell 10');
        Observer.Expect('captionML', 'Ext 88292 Cell 11 | Ext 88292 Cell 11 | Ext 88292 Cell 11 | Ext 88292 Cell 11 | Ext 88292 Cell 11');
        Observer.Expect('mlCaption', 'Ext 88292 Cell 12 | Ext 88292 Cell 12 | Ext 88292 Cell 12 | Ext 88292 Cell 12 | Ext 88292 Cell 12');
        Observer.Expect('mlML', 'Ext 88292 Cell 13 | Ext 88292 Cell 13 | Ext 88292 Cell 13 | Ext 88292 Cell 13 | Ext 88292 Cell 13');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtModify_CaptionOfSeveralExtensions_Three()
    // CLAIM: which extension's caption stands when several of one app change the same field. The extensions in file order: 88295 'TX Cap C Mike'; 88293 'TX Cap C Zulu'; 88294 'TX Cap C Alpha'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('captionCaption', CaptionsOf(Database::"TableExt Caption Three", 10) + ' | ' + FieldTableCaption(Database::"TableExt Caption Three", 10) + ' | ' + NamesInErrors(Database::"TableExt Caption Three", 10));
        Observer.Observe('captionML', CaptionsOf(Database::"TableExt Caption Three", 11) + ' | ' + FieldTableCaption(Database::"TableExt Caption Three", 11) + ' | ' + NamesInErrors(Database::"TableExt Caption Three", 11));
        Observer.Observe('mlCaption', CaptionsOf(Database::"TableExt Caption Three", 12) + ' | ' + FieldTableCaption(Database::"TableExt Caption Three", 12) + ' | ' + NamesInErrors(Database::"TableExt Caption Three", 12));
        Observer.Observe('mlML', CaptionsOf(Database::"TableExt Caption Three", 13) + ' | ' + FieldTableCaption(Database::"TableExt Caption Three", 13) + ' | ' + NamesInErrors(Database::"TableExt Caption Three", 13));
        Observer.Expect('captionCaption', 'Ext 88295 Cell 10 | Ext 88295 Cell 10 | Ext 88295 Cell 10 | Ext 88295 Cell 10 | Ext 88295 Cell 10');
        Observer.Expect('captionML', 'Ext 88295 Cell 11 | Ext 88295 Cell 11 | Ext 88295 Cell 11 | Ext 88295 Cell 11 | Ext 88295 Cell 11');
        Observer.Expect('mlCaption', 'Ext 88295 Cell 12 | Ext 88295 Cell 12 | Ext 88295 Cell 12 | Ext 88295 Cell 12 | Ext 88295 Cell 12');
        Observer.Expect('mlML', 'Ext 88295 Cell 13 | Ext 88295 Cell 13 | Ext 88295 Cell 13 | Ext 88295 Cell 13 | Ext 88295 Cell 13');
        Observer.Verify();
    end;

    local procedure CaptionInTableFilter(FieldNo: Integer): Text
    var
        Holder: Record "ALT TableFilter Holder";
    begin
        Evaluate(Holder."Filter Value", StrSubstNo('TableExt Caption Row: Cell %1=A', FieldNo));
        exit(Format(Holder."Filter Value"));
    end;

    local procedure MemberCaptions(TableNo: Integer; FieldNo: Integer): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableNo);
        exit(RecRef.Field(FieldNo).OptionCaption());
    end;

    local procedure CaptionsOf(TableNo: Integer; FieldNo: Integer): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableNo);
        exit(DirectCaption(TableNo, FieldNo) + ' | ' + RecRef.Field(FieldNo).Caption());
    end;

    local procedure FieldTableCaption(TableNo: Integer; FieldNo: Integer): Text
    var
        FieldRec: Record Field;
    begin
        FieldRec.Get(TableNo, FieldNo);
        exit(FieldRec."Field Caption");
    end;

    local procedure NamesInErrors(TableNo: Integer; FieldNo: Integer): Text
    var
        RecRef: RecordRef;
        FilterText: Text;
    begin
        RecRef.Open(TableNo);
        asserterror RecRef.Field(FieldNo).SetFilter('..');
        FilterText := GetLastErrorText();
        asserterror RecRef.Field(FieldNo).TestField();
        exit(NameBetween(FilterText, 'valid for the ', ' field on the ') + ' | ' + NameBetween(GetLastErrorText(), '', ' must have a value'));
    end;

    local procedure NameBetween(Text: Text; Before: Text; After: Text): Text
    var
        Start: Integer;
    begin
        Start := 1;
        if Before <> '' then
            Start := StrPos(Text, Before) + StrLen(Before);
        if StrPos(Text, After) = 0 then
            exit('other text: ' + Text);
        exit(CopyStr(Text, Start, StrPos(Text, After) - Start));
    end;

    local procedure DirectCaption(TableNo: Integer; FieldNo: Integer): Text
    var
        Row: Record "TableExt Caption Row";
        TwoA: Record "TableExt Caption Two A";
        TwoB: Record "TableExt Caption Two B";
        Three: Record "TableExt Caption Three";
    begin
        case TableNo of
            Database::"TableExt Caption Row":
                case FieldNo of
                    10:
                        exit(Row.FieldCaption("Cell 10"));
                    11:
                        exit(Row.FieldCaption("Cell 11"));
                    12:
                        exit(Row.FieldCaption("Cell 12"));
                    13:
                        exit(Row.FieldCaption("Cell 13"));
                    14:
                        exit(Row.FieldCaption("Cell 14"));
                    15:
                        exit(Row.FieldCaption("Cell 15"));
                    16:
                        exit(Row.FieldCaption("Cell 16"));
                    17:
                        exit(Row.FieldCaption("Cell 17"));
                    18:
                        exit(Row.FieldCaption("Cell 18"));
                    19:
                        exit(Row.FieldCaption("Cell 19"));
                    20:
                        exit(Row.FieldCaption("Cell 20"));
                    21:
                        exit(Row.FieldCaption("Cell 21"));
                    22:
                        exit(Row.FieldCaption("Cell 22"));
                    23:
                        exit(Row.FieldCaption("Cell 23"));
                    24:
                        exit(Row.FieldCaption("Cell 24"));
                    25:
                        exit(Row.FieldCaption("Cell 25"));
                    26:
                        exit(Row.FieldCaption("Cell 26"));
                    27:
                        exit(Row.FieldCaption("Cell 27"));
                end;
            Database::"TableExt Caption Two A":
                case FieldNo of
                    10:
                        exit(TwoA.FieldCaption("Cell 10"));
                    11:
                        exit(TwoA.FieldCaption("Cell 11"));
                    12:
                        exit(TwoA.FieldCaption("Cell 12"));
                    13:
                        exit(TwoA.FieldCaption("Cell 13"));
                end;
            Database::"TableExt Caption Two B":
                case FieldNo of
                    10:
                        exit(TwoB.FieldCaption("Cell 10"));
                    11:
                        exit(TwoB.FieldCaption("Cell 11"));
                    12:
                        exit(TwoB.FieldCaption("Cell 12"));
                    13:
                        exit(TwoB.FieldCaption("Cell 13"));
                end;
            Database::"TableExt Caption Three":
                case FieldNo of
                    10:
                        exit(Three.FieldCaption("Cell 10"));
                    11:
                        exit(Three.FieldCaption("Cell 11"));
                    12:
                        exit(Three.FieldCaption("Cell 12"));
                    13:
                        exit(Three.FieldCaption("Cell 13"));
                end;
        end;
    end;
}

table 88287 "TableExt Caption Row"
{
    // local object: the Caption and CaptionML of its fields are under test (al-runner issue 8213)
    Caption = 'Caption Rows';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(10; "Cell 10"; Code[20]) { Caption = 'Base 10'; }
        field(11; "Cell 11"; Code[20]) { CaptionML = ENU = 'Base ML 11'; }
        field(12; "Cell 12"; Code[20]) { CaptionML = ENU = 'Base ML 12'; }
        field(13; "Cell 13"; Code[20]) { CaptionML = DEU = 'Basis 13'; }
        field(14; "Cell 14"; Code[20]) { Caption = 'Base 14'; }
        field(15; "Cell 15"; Code[20]) { Caption = 'Base 15'; }
        field(16; "Cell 16"; Code[20]) { CaptionML = ENU = 'Base ML 16'; }
        field(17; "Cell 17"; Code[20]) { CaptionML = ENU = 'Base ML 17', DEU = 'Basis 17'; }
        field(18; "Cell 18"; Code[20]) { CaptionML = ENU = 'Base ML 18', DEU = 'Basis 18'; }
        field(19; "Cell 19"; Code[20]) { CaptionML = ENU = 'Base ML 19', DEU = 'Basis 19'; }
        field(20; "Cell 20"; Code[20]) { CaptionML = DEU = 'Basis 20'; }
        field(21; "Cell 21"; Code[20]) { CaptionML = DEU = 'Basis 21'; }
        field(22; "Cell 22"; Code[20]) { }
        field(23; "Cell 23"; Code[20]) { }
        field(24; "Cell 24"; Code[20]) { }
        field(25; "Cell 25"; Code[20]) { Caption = 'Base 25'; }
        field(26; "Cell 26"; Code[20]) { CaptionML = ENU = 'Base ML 26'; }
        field(27; "Cell 27"; Code[20]) { CaptionML = ENU = 'Base ML 27', DEU = 'Basis 27'; }
        field(40; "Option 1"; Option) { OptionMembers = A,B; OptionCaption = 'BaseA,BaseB'; }
        field(41; "Option 2"; Option) { OptionMembers = A,B; OptionCaptionML = ENU = 'BaseA,BaseB'; }
        field(42; "Option 3"; Option) { OptionMembers = A,B; OptionCaptionML = ENU = 'BaseA,BaseB'; }
        field(50; "Number 50"; Integer) { Caption = 'Base 50'; }
        field(51; "Number 51"; Integer) { CaptionML = ENU = 'Base ML 51'; }
        field(52; "Number 52"; Integer) { Caption = 'Base 52'; }
        field(53; "Number 53"; Integer) { CaptionML = ENU = 'Base ML 53'; }
        field(54; "Number 54"; Integer) { CaptionML = ENU = 'Base ML 54', DEU = 'Basis 54'; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 88287 "TableExt Caption Row Ext" extends "TableExt Caption Row"
{
    // local object: the Caption and CaptionML of its modify blocks are under test
    fields
    {
        modify("Cell 10") { CaptionML = ENU = 'Ext ML 10'; }
        modify("Cell 11") { Caption = 'Ext 11'; }
        modify("Cell 12") { CaptionML = ENU = 'Ext ML 12'; }
        modify("Cell 14") { Caption = 'Ext 14'; }
        modify("Cell 15") { CaptionML = DEU = 'Erw 15'; }
        modify("Cell 16") { CaptionML = DEU = 'Erw 16'; }
        modify("Cell 17") { CaptionML = DEU = 'Erw 17'; }
        modify("Cell 18") { CaptionML = ENU = 'Ext ML 18'; }
        modify("Cell 19") { Caption = 'Ext 19'; }
        modify("Cell 20") { Caption = 'Ext 20'; }
        modify("Cell 21") { CaptionML = ENU = 'Ext ML 21'; }
        modify("Cell 22") { Caption = 'Ext 22'; }
        modify("Cell 23") { CaptionML = ENU = 'Ext ML 23'; }
        modify("Cell 24") { CaptionML = DEU = 'Erw 24'; }
        modify("Cell 25") { CaptionML = ENU = 'Ext ML 25', DEU = 'Erw 25'; }
        modify("Option 1") { OptionCaptionML = ENU = 'ExtA,ExtB'; }
        modify("Option 2") { OptionCaption = 'ExtA,ExtB'; }
        modify("Option 3") { OptionCaptionML = ENU = 'ExtA,ExtB'; }
        modify("Number 50") { CaptionML = ENU = 'Ext ML 50'; }
        modify("Number 51") { Caption = 'Ext 51'; }
        modify("Number 52") { CaptionML = DEU = 'Erw 52'; }
    }
}

page 88287 "TableExt Caption Card"
{
    // local object: its controls show the captions of the fields under test
    PageType = Card;
    SourceTable = "TableExt Caption Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Cell10; Rec."Cell 10") { }
            field(Cell11; Rec."Cell 11") { }
            field(Cell12; Rec."Cell 12") { }
            field(Cell13; Rec."Cell 13") { }
            field(Cell14; Rec."Cell 14") { }
            field(Cell15; Rec."Cell 15") { }
            field(Cell16; Rec."Cell 16") { }
            field(Cell17; Rec."Cell 17") { }
            field(Cell18; Rec."Cell 18") { }
            field(Cell19; Rec."Cell 19") { }
            field(Cell20; Rec."Cell 20") { }
            field(Cell21; Rec."Cell 21") { }
            field(Cell22; Rec."Cell 22") { }
            field(Cell23; Rec."Cell 23") { }
            field(Cell24; Rec."Cell 24") { }
            field(Cell25; Rec."Cell 25") { }
            field(Cell26; Rec."Cell 26") { }
            field(Cell27; Rec."Cell 27") { }
            field(Number50; Rec."Number 50") { }
            field(Number51; Rec."Number 51") { }
            field(Number52; Rec."Number 52") { }
            field(Number53; Rec."Number 53") { }
            field(Number54; Rec."Number 54") { }
        }
    }
}

table 88288 "TableExt Caption Two A"
{
    // local object: the captions its extensions set are under test (al-runner issue 8213)
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(10; "Cell 10"; Code[20]) { Caption = 'Base 10'; }
        field(11; "Cell 11"; Code[20]) { Caption = 'Base 11'; }
        field(12; "Cell 12"; Code[20]) { Caption = 'Base 12'; }
        field(13; "Cell 13"; Code[20]) { CaptionML = ENU = 'Base ML 13'; }
        field(20; "Option"; Option) { OptionMembers = A,B; OptionCaption = 'BaseA,BaseB'; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 88290 "TX Cap A Alpha" extends "TableExt Caption Two A"
{
    // local object: its id, name, place in the file and captions are under test
    fields
    {
        modify("Cell 10") { Caption = 'Ext 88290 Cell 10'; }
        modify("Cell 11") { CaptionML = ENU = 'Ext 88290 Cell 11'; }
        modify("Cell 12") { Caption = 'Ext 88290 Cell 12'; }
        modify("Cell 13") { CaptionML = ENU = 'Ext 88290 Cell 13'; }
        modify("Option") { OptionCaptionML = ENU = 'Ext 88290 A,Ext 88290 B'; }
    }
}

tableextension 88289 "TX Cap A Zulu" extends "TableExt Caption Two A"
{
    // local object: its id, name, place in the file and captions are under test
    fields
    {
        modify("Cell 10") { Caption = 'Ext 88289 Cell 10'; }
        modify("Cell 11") { Caption = 'Ext 88289 Cell 11'; }
        modify("Cell 12") { CaptionML = ENU = 'Ext 88289 Cell 12'; }
        modify("Cell 13") { CaptionML = ENU = 'Ext 88289 Cell 13'; }
        modify("Option") { OptionCaption = 'Ext 88289 A,Ext 88289 B'; }
    }
}

table 88289 "TableExt Caption Two B"
{
    // local object: the captions its extensions set are under test (al-runner issue 8213)
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(10; "Cell 10"; Code[20]) { Caption = 'Base 10'; }
        field(11; "Cell 11"; Code[20]) { Caption = 'Base 11'; }
        field(12; "Cell 12"; Code[20]) { Caption = 'Base 12'; }
        field(13; "Cell 13"; Code[20]) { CaptionML = ENU = 'Base ML 13'; }
        field(20; "Option"; Option) { OptionMembers = A,B; OptionCaption = 'BaseA,BaseB'; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 88291 "TX Cap B Alpha" extends "TableExt Caption Two B"
{
    // local object: its id, name, place in the file and captions are under test
    fields
    {
        modify("Cell 10") { Caption = 'Ext 88291 Cell 10'; }
        modify("Cell 11") { Caption = 'Ext 88291 Cell 11'; }
        modify("Cell 12") { CaptionML = ENU = 'Ext 88291 Cell 12'; }
        modify("Cell 13") { CaptionML = ENU = 'Ext 88291 Cell 13'; }
        modify("Option") { OptionCaption = 'Ext 88291 A,Ext 88291 B'; }
    }
}

tableextension 88292 "TX Cap B Zulu" extends "TableExt Caption Two B"
{
    // local object: its id, name, place in the file and captions are under test
    fields
    {
        modify("Cell 10") { Caption = 'Ext 88292 Cell 10'; }
        modify("Cell 11") { CaptionML = ENU = 'Ext 88292 Cell 11'; }
        modify("Cell 12") { Caption = 'Ext 88292 Cell 12'; }
        modify("Cell 13") { CaptionML = ENU = 'Ext 88292 Cell 13'; }
        modify("Option") { OptionCaptionML = ENU = 'Ext 88292 A,Ext 88292 B'; }
    }
}

table 88290 "TableExt Caption Three"
{
    // local object: the captions its extensions set are under test (al-runner issue 8213)
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(10; "Cell 10"; Code[20]) { Caption = 'Base 10'; }
        field(11; "Cell 11"; Code[20]) { Caption = 'Base 11'; }
        field(12; "Cell 12"; Code[20]) { Caption = 'Base 12'; }
        field(13; "Cell 13"; Code[20]) { CaptionML = ENU = 'Base ML 13'; }
        field(20; "Option"; Option) { OptionMembers = A,B; OptionCaption = 'BaseA,BaseB'; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 88295 "TX Cap C Mike" extends "TableExt Caption Three"
{
    // local object: its id, name, place in the file and captions are under test
    fields
    {
        modify("Cell 10") { Caption = 'Ext 88295 Cell 10'; }
        modify("Cell 11") { Caption = 'Ext 88295 Cell 11'; }
        modify("Cell 12") { CaptionML = ENU = 'Ext 88295 Cell 12'; }
        modify("Cell 13") { CaptionML = ENU = 'Ext 88295 Cell 13'; }
        modify("Option") { OptionCaption = 'Ext 88295 A,Ext 88295 B'; }
    }
}

tableextension 88293 "TX Cap C Zulu" extends "TableExt Caption Three"
{
    // local object: its id, name, place in the file and captions are under test
    fields
    {
        modify("Cell 10") { Caption = 'Ext 88293 Cell 10'; }
        modify("Cell 11") { Caption = 'Ext 88293 Cell 11'; }
        modify("Cell 12") { CaptionML = ENU = 'Ext 88293 Cell 12'; }
        modify("Cell 13") { CaptionML = ENU = 'Ext 88293 Cell 13'; }
        modify("Option") { OptionCaption = 'Ext 88293 A,Ext 88293 B'; }
    }
}

tableextension 88294 "TX Cap C Alpha" extends "TableExt Caption Three"
{
    // local object: its id, name, place in the file and captions are under test
    fields
    {
        modify("Cell 10") { Caption = 'Ext 88294 Cell 10'; }
        modify("Cell 11") { CaptionML = ENU = 'Ext 88294 Cell 11'; }
        modify("Cell 12") { Caption = 'Ext 88294 Cell 12'; }
        modify("Cell 13") { CaptionML = ENU = 'Ext 88294 Cell 13'; }
        modify("Option") { OptionCaptionML = ENU = 'Ext 88294 A,Ext 88294 B'; }
    }
}
