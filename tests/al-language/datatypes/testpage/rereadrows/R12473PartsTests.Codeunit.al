// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473PartsObjects.al
// Probe: al-runner pull request 12473, review round 4: which triggers run, in which order, at View or Edit when the
//   current List row is gone and the List has ListPart parts of another table, of its own table, or both.
// Traces: G/C = OnAfterGetRecord/OnAfterGetCurrRecord of the List, 1G/2C.. = line parts 1 to 4, uG/vC = own-table
//   parts U and V, followed by the row. Rows A, B, D with one line each. The trace is cleared right before the last
//   View() or Edit(). "Gone" is deleted unless the name says FilteredOut.
// Not measured: a part on a temporary table. Edit cells equal to their View cell are pinned once (two line parts).
// Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 87581 "RVQ P Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ P Log";

    [Test]
    procedure NoParts_MiddleRowDeletedView_PreviousRowRead()
    begin
        Parts0(ByBuild(
            'log=[GA GA CA] row=A',
            'log=[GD GA GD GD CD] row=D'));
    end;

    [Test]
    procedure OneLinePart_RowDeletedView_PartReadTwice()
    begin
        Parts1('B', false, false, ByBuild(
            'log=[GA GA CA 1GB 1CB 1GA 1GA 1CA] row=A',
            'log=[GD GA GD GD CD 1GB 1CB 1GD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure TwoLineParts_RowDeletedView_OldThenNewRows()
    begin
        Parts2('B', false, false, false, ByBuild(
            'log=[GA GA CA 2GB 2CB 1GB 1CB 2GA 2GA 2CA 1GA 1GA 1CA] row=A',
            'log=[GD GA GD GD CD 2GB 2CB 1GB 1CB 2GD 2GD 2CD 1GD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure ThreeLineParts_RowDeletedView_PartOrderKept()
    begin
        Parts3(ByBuild(
            'log=[GA GA CA 3GB 3CB 1GB 1CB 2GB 2CB 3GA 3GA 3CA 1GA 1GA 1CA 2GA 2GA 2CA] row=A',
            'log=[GD GA GD GD CD 3GB 3CB 1GB 1CB 2GB 2CB 3GD 3GD 3CD 1GD 1GD 1CD 2GD 2GD 2CD] row=D'));
    end;

    [Test]
    procedure FourLineParts_RowDeletedView_PartOrderKept()
    begin
        Parts4(false, false,
            ByBuild(
            'log=[GA GA CA 3GB 3CB 1GB 1CB 4GB 4CB 2GB 2CB 3GA 3GA 3CA 1GA 1GA 1CA 4GA 4GA 4CA 2GA 2GA 2CA] row=A',
            'log=[GD GA GD GD CD 3GB 3CB 1GB 1CB 4GB 4CB 2GB 2CB 3GD 3GD 3CD 1GD 1GD 1CD 4GD 4GD 4CD 2GD 2GD 2CD] row=D'));
    end;

    [Test]
    procedure TwoLineParts_RowDeletedEdit_SameAsView()
    begin
        Parts2('B', true, false, false, ByBuild(
            'log=[GA GA CA 2GB 2CB 1GB 1CB 2GA 2GA 2CA 1GA 1GA 1CA] row=A',
            'log=[GD GA GD GD CD 2GB 2CB 1GB 1CB 2GD 2GD 2CD 1GD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure TwoLineParts_LastRowDeleted_PreviousRowRead()
    begin
        Parts2('D', false, false, false, ByBuild(
            'log=[GB GB CB 2GD 2CD 1GD 1CD 2GB 2GB 2CB 1GB 1GB 1CB] row=B',
            'log=[GB GA GB GB CB 2GD 2CD 1GD 1CD 2GB 2GB 2CB 1GB 1GB 1CB] row=B'));
    end;

    [Test]
    procedure TwoLineParts_RowFilteredOut_SameAsDeleted()
    begin
        Parts2('B', false, true, false, ByBuild(
            'log=[GA GA CA 2GB 2CB 1GB 1CB 2GA 2GA 2CA 1GA 1GA 1CA] row=A',
            'log=[GD GA GD GD CD 2GB 2CB 1GB 1CB 2GD 2GD 2CD 1GD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure TwoLineParts_NewRowWithoutLines_OnlyCurrRecord()
    begin
        Parts2('B', false, false, true, ByBuild(
            'log=[GA GA CA 2GB 2CB 1GB 1CB 2CA 1CA] row=A',
            'log=[GD GA GD GD CD 2GB 2CB 1GB 1CB 2GD 2GD 2CD 1GD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure OwnLinkNo_RowDeletedView_PartThenListAgain()
    begin
        OwnLinkNo('B', false, false, ByBuild(
            'log=[GA GA CA uGA uGA uCA GA CA] row=A part=B>A',
            'log=[GD GA GD GD CD uGD uGD uCD GD CD] row=D part=B>D'));
    end;

    [Test]
    procedure OwnLinkNo_RowDeletedEdit_PartCurrRecordFirst()
    begin
        OwnLinkNo('B', true, false, ByBuild(
            'log=[GA GA CA uCB uGA uGA uCA GA CA] row=A part=B>A',
            'log=[GD GA GD GD CD uGD uGD uCD GD CD] row=D part=B>D'));
    end;

    [Test]
    procedure OwnLinkNo_FirstRowDeleted_NextRowRead()
    begin
        OwnLinkNo('A', false, false, ByBuild(
            'log=[GB GB CB uGB uGB uCB GB CB] row=B part=A>B',
            'log=[GB GD GB GB CB uGB uGB uCB GB CB] row=B part=A>B'));
    end;

    [Test]
    procedure OwnLinkGroup_RowDeletedView_PartThenListAgain()
    begin
        OwnLinkGroup(false, ByBuild(
            'log=[GA GA CA uGA uGA uCA GA CA] row=A part=B>A',
            'log=[GD GA GD GD CD uGD uGD uCD GD CD] row=D part=B>D'));
    end;

    [Test]
    procedure OwnLinkGroup_RowDeletedEdit_PartCurrRecordFirst()
    begin
        OwnLinkGroup(true, ByBuild(
            'log=[GA GA CA uC uGA uGA uCA GA CA] row=A part=B>A',
            'log=[GD GA GD GD CD uGD uGD uCD GD CD] row=D part=B>D'));
    end;

    [Test]
    procedure OwnUnlinked_PartOnDeletedRow_ReadAgain()
    begin
        OwnUnlinked('B', 'B', false, ByBuild(
            'log=[GA GA CA uGA uGA uCA GA CA uGA uCA] row=A part=B>A',
            'log=[GD GA GD GD CD uGD uGA uGD uGD uCD GD CD] row=D part=B>D'));
    end;

    [Test]
    procedure OwnUnlinked_PartOnFirstDeletedRow_ReadAgain()
    begin
        OwnUnlinked('A', '', false, ByBuild(
            'log=[GB GB CB uGB uGB uCB GB CB uGB uCB] row=B part=A>B',
            'log=[GB GD GB GB CB uGB uGD uGB uGB uCB GB CB] row=B part=A>B'));
    end;

    [Test]
    procedure OwnUnlinked_PartOnOtherRow_PartStays()
    begin
        OwnUnlinked('B', '', false, ByEachBuild(
            'log=[GA GA CA uGA uCA uGA uCA] row=A part=A>A',
            'log=[GD GA GD GD CD uGA uCA uGA uCA uGA uGD uGA uGA uCA] row=D part=A>A',
            'log=[GD GA GD GD CD uGA uCA uGA uCA] row=D part=A>A'));
    end;

    [Test]
    procedure TwoOwnUnlinked_FirstRowDeleted_BothPartsRead()
    var
        TP: TestPage "RVQ P Own Two";
        Trace: Text;
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey('A');
        Gone(false, 'A');
        Log.Take();
        TP.View().Invoke();
        Trace := Log.Take();
        Assert.AreEqual(
            ByBuild(
                'log=[GB GB CB vGB vGB vCB uGB uGB uCB GB CB GB CB vGB vCB vGB vCB uGB uCB uGB uCB] row=B U=B V=B',
                'log=[GB GD GB GB CB vGB vGD vGB vGB vCB uGB uGD uGB uGB uCB GB CB GB CB vGB vCB] row=B U=B V=B'),
            StrSubstNo('log=[%1] row=%2 U=%3 V=%4', Trace, TP."No.".Value(), TP.U."No.".Value(), TP.V."No.".Value()),
            'two own-table parts');
    end;

    [Test]
    procedure OwnLinkNo_RowFilteredOut_PartKeepsOldRowFirst()
    begin
        OwnLinkNo('B', false, true, ByBuild(
            'log=[GA GA CA uGB uCB uGA uGA uCA GB] row=A part=B>A',
            'log=[GD GA GD GD CD uGB uCB uGD uGD uCD GB] row=D part=B>D'));
    end;

    [Test]
    procedure OwnLinkNo_LastRowFilteredOut_PreviousRowRead()
    begin
        OwnLinkNo('D', false, true, ByBuild(
            'log=[GB GB CB uGD uCD uGB uGB uCB GD] row=B part=D>B',
            'log=[GB GA GB GB CB uGD uCD uGB uGB uCB GD] row=B part=D>B'));
    end;

    [Test]
    procedure OwnUnlinked_PartOnFilteredOutRow_PartStays()
    begin
        OwnUnlinked('B', 'B', true, ByBuild(
            'log=[GA GA CA uGB uCB GB] row=A part=B>B',
            'log=[GD GA GD GD CD uGB uCB GB] row=D part=B>B'));
    end;

    [Test]
    procedure OwnUnlinked_PartOnOtherRowFilteredOut_PartReadAgain()
    begin
        OwnUnlinked('B', '', true, ByEachBuild(
            'log=[GA GA CA uGA uCA uGB uGB uCB] row=A part=A>A',
            'log=[GD GA GD GD CD uGA uCA uGB uGB uCB] row=D part=A>A',
            'log=[GD GA GD GD CD uGA uCA uGB uGB uCB uGB uCB] row=D part=A>A'));
    end;

    [Test]
    procedure OneLinePart_RowAndLinesDeletedView_NoOldRowRead()
    begin
        Parts1('B', false, true, ByBuild(
            'log=[GA GA CA 1GA 1GA 1CA] row=A',
            'log=[GD GA GD GD CD 1GD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure OneLinePart_RowAndLinesDeletedEdit_CurrRecordFirst()
    begin
        Parts1('B', true, true, ByBuild(
            'log=[GA GA CA 1CB 1GA 1GA 1CA] row=A',
            'log=[GD GA GD GD CD 1GD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure TwoLineParts_RowAndLinesDeletedView_NoOldRowRead()
    begin
        Parts2Gone('B', false, ByBuild(
            'log=[GA GA CA 2GA 2GA 2CA 1GA 1GA 1CA] row=A',
            'log=[GD GA GD GD CD 2GD 2GD 2CD 1GD 1GD 1CD 2GD 2CD] row=D'));
    end;

    [Test]
    procedure TwoLineParts_RowAndLinesDeletedEdit_CurrRecordFirst()
    begin
        Parts2Gone('B', true, ByBuild(
            'log=[GA GA CA 2CB 1CB 2GA 2GA 2CA 1GA 1GA 1CA] row=A',
            'log=[GD GA GD GD CD 2GD 2GD 2CD 1GD 1GD 1CD 2GD 2CD] row=D'));
    end;

    [Test]
    procedure TwoLineParts_LastRowAndLinesDeleted_NoOldRowRead()
    begin
        Parts2Gone('D', false, ByBuild(
            'log=[GB GB CB 2GB 2GB 2CB 1GB 1GB 1CB] row=B',
            'log=[GB GA GB GB CB 2GB 2GB 2CB 1GB 1GB 1CB 2GB 2CB] row=B'));
    end;

    [Test]
    procedure FourLineParts_RowAndLinesDeletedView_NoOldRowRead()
    begin
        Parts4(false, true, ByBuild(
            'log=[GA GA CA 3GA 3GA 3CA 1GA 1GA 1CA 4GA 4GA 4CA 2GA 2GA 2CA] row=A',
            'log=[GD GA GD GD CD 3GD 3GD 3CD 1GD 1GD 1CD 4GD 4GD 4CD 2GD 2GD 2CD 3GD 3CD 3GD 3CD 3GD 3CD 1GD 1CD 1GD 1CD 4GD 4CD] row=D'));
    end;

    [Test]
    procedure FourLineParts_RowAndLinesDeletedEdit_CurrRecordFirst()
    begin
        Parts4(true, true, ByBuild(
            'log=[GA GA CA 3CB 1CB 4CB 2CB 3GA 3GA 3CA 1GA 1GA 1CA 4GA 4GA 4CA 2GA 2GA 2CA] row=A',
            'log=[GD GA GD GD CD 3GD 3GD 3CD 1GD 1GD 1CD 4GD 4GD 4CD 2GD 2GD 2CD 3GD 3CD 3GD 3CD 3GD 3CD 1GD 1CD 1GD 1CD 4GD 4CD] row=D'));
    end;

    [Test]
    procedure LineThenOwnPart_RowDeletedView_LinePartFirst()
    begin
        Mix(false, false, ByBuild(
            'log=[GA GA CA 1GB 1CB 1GA 1GA 1CA uGA uGA uCA GA CA] row=A',
            'log=[GD GA GD GD CD 1GB 1CB uGD uGD uCD 1GD 1GD 1CD GD CD] row=D'));
    end;

    [Test]
    procedure LineThenOwnPart_RowDeletedEdit_OwnCurrRecordEarly()
    begin
        Mix(true, false, ByBuild(
            'log=[GA GA CA 1GB 1CB uCB 1GA 1GA 1CA uGA uGA uCA GA CA] row=A',
            'log=[GD GA GD GD CD 1GB 1CB uGD uGD uCD 1GD 1GD 1CD GD CD] row=D'));
    end;

    [Test]
    procedure LineThenOwnPart_RowAndLinesDeleted_NoOldLineRead()
    begin
        Mix(false, true, ByBuild(
            'log=[GA GA CA 1GA 1GA 1CA uGA uGA uCA GA CA] row=A',
            'log=[GD GA GD GD CD 1GD 1GD 1CD uGD uGD uCD GD CD] row=D'));
    end;

    [Test]
    procedure OwnThenLinePart_RowDeletedView_OwnPartBeforeNewLine()
    begin
        MixReversed(false, ByBuild(
            'log=[GA GA CA 1GB 1CB uGA uGA uCA 1GA 1GA 1CA GA CA] row=A',
            'log=[GD GA GD GD CD uGD uGD uCD 1GB 1CB 1GD 1GD 1CD GD CD] row=D'));
    end;

    [Test]
    procedure OwnThenLinePart_RowDeletedEdit_OwnCurrRecordFirst()
    begin
        MixReversed(true, ByBuild(
            'log=[GA GA CA uCB 1GB 1CB uGA uGA uCA 1GA 1GA 1CA GA CA] row=A',
            'log=[GD GA GD GD CD uGD uGD uCD 1GB 1CB 1GD 1GD 1CD GD CD] row=D'));
    end;

    [Test]
    procedure UnlinkedLinePart_OtherRowDeleted_PartStays()
    begin
        UnlinkedLines('B', false, ByBuild(
            'log=[GA GA CA 1GA 1CA] row=A part=A>A',
            'log=[GD GA GD GD CD 1GA 1CA] row=D part=A>A'));
    end;

    [Test]
    procedure UnlinkedLinePart_ShownRowDeleted_LineKept()
    begin
        UnlinkedLines('A', false, ByBuild(
            'log=[GB GB CB 1GA 1CA] row=B part=A>A',
            'log=[GB GD GB GB CB 1GA 1CA] row=B part=A>A'));
    end;

    [Test]
    procedure UnlinkedLinePart_ShownRowAndLinesDeleted_NextLineRead()
    begin
        UnlinkedLines('A', true, ByBuild(
            'log=[GB GB CB 1GB 1GB 1CB] row=B part=A>B',
            'log=[GB GD GB GB CB 1GB 1GD 1GB 1GB 1CB] row=B part=A>B'));
    end;

    // 28.5 reads one trace, 27.5 and 29.0 read another: the page reads one row more, and some cells end on another row.
    local procedure ByBuild(On285: Text; On275And290: Text): Text
    begin
#if BC28PLUS and not BC29PLUS
        exit(On285);
#else
        exit(On275And290);
#endif
    end;

    // The two cells where 27.5 and 29.0 also differ from each other.
    local procedure ByEachBuild(On285: Text; On275: Text; On290: Text): Text
    begin
#if BC29PLUS
        exit(On290);
#else
#if BC28PLUS
        exit(On285);
#else
        exit(On275);
#endif
#endif
    end;

    local procedure Rows()
    var
        Head: Record "RVQ P Head";
        Line: Record "RVQ P Line";
        No: Text;
        Numbers: List of [Text];
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Numbers.Add('A');
        Numbers.Add('B');
        Numbers.Add('D');
        foreach No in Numbers do begin
            Head."No." := No;
            Head.Txt := 'a';
            Head.Grp := 'g' + No;
            Head.Insert();
            Line."Head No." := No;
            Line."Line No." := 1;
            Line.Insert();
        end;
        Commit();
    end;

    // FilteredOut: the row leaves the filter Txt = 'a'. Otherwise it is deleted.
    local procedure Gone(FilteredOut: Boolean; No: Code[10])
    var
        Head: Record "RVQ P Head";
    begin
        Head.Get(No);
        if FilteredOut then begin
            Head.Txt := 'x';
            Head.Modify();
        end else
            Head.Delete();
    end;

    local procedure DeleteLines(No: Code[10])
    var
        Line: Record "RVQ P Line";
    begin
        Line.SetRange("Head No.", No);
        Line.DeleteAll();
    end;

    local procedure Parts0(Expected: Text)
    var
        TP: TestPage "RVQ P List 0";
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey('B');
        Gone(false, 'B');
        Log.Take();
        TP.View().Invoke();
        Assert.AreEqual(Expected, StrSubstNo('log=[%1] row=%2', Log.Take(), TP."No.".Value()), 'no parts');
    end;

    local procedure Parts1(No: Code[10]; ToEdit: Boolean; Lines: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P List 1";
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey(No);
        if ToEdit then
            TP.View().Invoke();
        Gone(false, No);
        if Lines then
            DeleteLines(No);
        Log.Take();
        if ToEdit then
            TP.Edit().Invoke()
        else
            TP.View().Invoke();
        Assert.AreEqual(Expected, StrSubstNo('log=[%1] row=%2', Log.Take(), TP."No.".Value()), 'one line part');
    end;

    local procedure Parts2(No: Code[10]; ToEdit: Boolean; FilteredOut: Boolean; NewRowWithoutLines: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P List 2";
    begin
        Rows();
        if NewRowWithoutLines then begin
            DeleteLines('A');
            Commit();
        end;
        TP.OpenEdit();
        if FilteredOut then
            TP.Filter.SetFilter(Txt, 'a');
        TP.GoToKey(No);
        if ToEdit then
            TP.View().Invoke();
        Gone(FilteredOut, No);
        Log.Take();
        if ToEdit then
            TP.Edit().Invoke()
        else
            TP.View().Invoke();
        Assert.AreEqual(Expected, StrSubstNo('log=[%1] row=%2', Log.Take(), TP."No.".Value()), 'two line parts');
    end;

    local procedure Parts2Gone(No: Code[10]; ToEdit: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P List 2";
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey(No);
        if ToEdit then
            TP.View().Invoke();
        Gone(false, No);
        DeleteLines(No);
        Log.Take();
        if ToEdit then
            TP.Edit().Invoke()
        else
            TP.View().Invoke();
        Assert.AreEqual(Expected, StrSubstNo('log=[%1] row=%2', Log.Take(), TP."No.".Value()), 'two line parts');
    end;

    local procedure Parts3(Expected: Text)
    var
        TP: TestPage "RVQ P List 3";
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey('B');
        Gone(false, 'B');
        Log.Take();
        TP.View().Invoke();
        Assert.AreEqual(Expected, StrSubstNo('log=[%1] row=%2', Log.Take(), TP."No.".Value()), 'three line parts');
    end;

    local procedure Parts4(ToEdit: Boolean; Lines: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P List 4";
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey('B');
        if ToEdit then
            TP.View().Invoke();
        Gone(false, 'B');
        if Lines then
            DeleteLines('B');
        Log.Take();
        if ToEdit then
            TP.Edit().Invoke()
        else
            TP.View().Invoke();
        Assert.AreEqual(Expected, StrSubstNo('log=[%1] row=%2', Log.Take(), TP."No.".Value()), 'four line parts');
    end;

    local procedure OwnLinkNo(No: Code[10]; ToEdit: Boolean; FilteredOut: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P Own Link No";
        Before: Text;
        Trace: Text;
    begin
        Rows();
        TP.OpenEdit();
        if FilteredOut then
            TP.Filter.SetFilter(Txt, 'a');
        TP.GoToKey(No);
        if ToEdit then
            TP.View().Invoke();
        Before := TP.U."No.".Value();
        Gone(FilteredOut, No);
        Log.Take();
        if ToEdit then
            TP.Edit().Invoke()
        else
            TP.View().Invoke();
        Trace := Log.Take();
        Assert.AreEqual(
            Expected,
            StrSubstNo('log=[%1] row=%2 part=%3>%4', Trace, TP."No.".Value(), Before, TP.U."No.".Value()),
            'own-table part linked on No.');
    end;

    // PartOn: the unlinked part is moved to this row first; empty leaves it where it opened.
    local procedure OwnUnlinked(No: Code[10]; PartOn: Code[10]; FilteredOut: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P Own Unlinked";
        Before: Text;
        Trace: Text;
    begin
        Rows();
        TP.OpenEdit();
        if FilteredOut then
            TP.Filter.SetFilter(Txt, 'a');
        TP.GoToKey(No);
        if PartOn <> '' then
            TP.U.GoToKey(PartOn);
        Before := TP.U."No.".Value();
        Gone(FilteredOut, No);
        Log.Take();
        TP.View().Invoke();
        Trace := Log.Take();
        Assert.AreEqual(
            Expected,
            StrSubstNo('log=[%1] row=%2 part=%3>%4', Trace, TP."No.".Value(), Before, TP.U."No.".Value()),
            'unlinked own-table part');
    end;

    local procedure OwnLinkGroup(ToEdit: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P Own Link Grp";
        Before: Text;
        Trace: Text;
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey('B');
        if ToEdit then
            TP.View().Invoke();
        Before := TP.U."No.".Value();
        Gone(false, 'B');
        Log.Take();
        if ToEdit then
            TP.Edit().Invoke()
        else
            TP.View().Invoke();
        Trace := Log.Take();
        Assert.AreEqual(
            Expected,
            StrSubstNo('log=[%1] row=%2 part=%3>%4', Trace, TP."No.".Value(), Before, TP.U."No.".Value()),
            'own-table part linked on Grp');
    end;

    local procedure Mix(ToEdit: Boolean; Lines: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P Mix";
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey('B');
        if ToEdit then
            TP.View().Invoke();
        Gone(false, 'B');
        if Lines then
            DeleteLines('B');
        Log.Take();
        if ToEdit then
            TP.Edit().Invoke()
        else
            TP.View().Invoke();
        Assert.AreEqual(Expected, StrSubstNo('log=[%1] row=%2', Log.Take(), TP."No.".Value()), 'line then own part');
    end;

    local procedure MixReversed(ToEdit: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P Mix Reversed";
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey('B');
        if ToEdit then
            TP.View().Invoke();
        Gone(false, 'B');
        Log.Take();
        if ToEdit then
            TP.Edit().Invoke()
        else
            TP.View().Invoke();
        Assert.AreEqual(Expected, StrSubstNo('log=[%1] row=%2', Log.Take(), TP."No.".Value()), 'own then line part');
    end;

    local procedure UnlinkedLines(No: Code[10]; Lines: Boolean; Expected: Text)
    var
        TP: TestPage "RVQ P Unlinked Lines";
        Before: Text;
        Trace: Text;
    begin
        Rows();
        TP.OpenEdit();
        TP.GoToKey(No);
        Before := TP.A."Head No.".Value();
        Gone(false, No);
        if Lines then
            DeleteLines(No);
        Log.Take();
        TP.View().Invoke();
        Trace := Log.Take();
        Assert.AreEqual(
            Expected,
            StrSubstNo('log=[%1] row=%2 part=%3>%4', Trace, TP."No.".Value(), Before, TP.A."Head No.".Value()),
            'unlinked line part');
    end;
}
