// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473GoneObjects.al
// Probe: al-runner pull request 12473, review round 3: which row the built-in Edit shows after View and a change on a
//   lookup List, and which triggers run when the current row is gone on a List with ListPart parts.
// Traces: G<No.>/C<No.> = OnAfterGetRecord/OnAfterGetCurrRecord of the list, 1G/2C.. = the triggers of part 1, 2, 3,
//   F(..) = OnFindRecord. The trace is cleared right before the last View() or Edit().
// Not measured: a lookup List with parts; a gone row with OnFindRecord or on a temporary list.
// Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 87510 "RVQ G Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ G Log";
        ByAction: Boolean;
        Seen: Text;

    [Test]
    [HandlerFunctions('LookupHandler')]
    procedure L01StoredSame_ChangedInView()
    begin
        Lookup(false, false, 'view=a row=B,changed ed=Yes log=[GB CB]');
    end;

    [Test]
    [HandlerFunctions('LookupHandler')]
    procedure L02StoredChangedOutOfView()
    begin
        Lookup(true, false, ByBuild(
            'view=a row=A,a ed=Yes log=[GA GA CA]',
            'view=a row=D,a ed=Yes log=[GD GA GD GD CD]'));
    end;

    [Test]
    [HandlerFunctions('FindHandler')]
    procedure L03FindRecordChangedInView()
    begin
        Lookup(false, true, 'view=a row=B,changed ed=Yes log=[F(=) GB CB]');
    end;

    [Test]
    [HandlerFunctions('FindHandler')]
    procedure L04FindRecordOutOfView()
    begin
        Lookup(true, true, ByBuild(
            'view=a row=A,a ed=Yes log=[F(=) GA F(=) GA CA]',
            'view=a row=D,a ed=Yes log=[F(=) F(=>) GD GA GD F(=) GD CD]'));
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure L05TempStoredTableChanged()
    begin
        Temp(false, 'view=a row=B,a ed=Yes log=[GB CB]');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure L06TempRowChangedByAction()
    begin
        Temp(true, 'view=changed row=B,changed ed=Yes log=[GB CB]');
    end;

    [Test]
    procedure G01MiddleGone2PartsView()
    begin
        Parts(2, 'B', false, ByBuild(
            'log=[GA GA CA 1GA 1GA 1CA 2GA 2GA 2CA GA CA GA CA] row=A',
            'log=[GD GA GD GD CD 1GD 1GD 1CD 2GD 2GD 2CD GD CD GD CD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure G02MiddleGone2PartsEdit()
    begin
        Parts(2, 'B', true, ByBuild(
            'log=[GA GA CA 1CB 2CB 1GA 1GA 1CA 2GA 2GA 2CA GA CA GA CA] row=A',
            'log=[GD GA GD GD CD 1GD 1GD 1CD 2GD 2GD 2CD GD CD GD CD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure G03MiddleGone3PartsView()
    begin
        Parts(3, 'B', false, ByBuild(
            'log=[GA GA CA 3GA 3GA 3CA 1GA 1GA 1CA 2GA 2GA 2CA GA CA GA CA GA CA] row=A',
            'log=[GD GA GD GD CD 3GD 3GD 3CD 1GD 1GD 1CD 2GD 2GD 2CD GD CD GD CD GD CD 3GD 3CD 3GD 3CD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure G04MiddleGone3PartsEdit()
    begin
        Parts(3, 'B', true, ByBuild(
            'log=[GA GA CA 3CB 1CB 2CB 3GA 3GA 3CA 1GA 1GA 1CA 2GA 2GA 2CA GA CA GA CA GA CA] row=A',
            'log=[GD GA GD GD CD 3GD 3GD 3CD 1GD 1GD 1CD 2GD 2GD 2CD GD CD GD CD GD CD 3GD 3CD 3GD 3CD 1GD 1CD] row=D'));
    end;

    [Test]
    procedure G05MiddleGone1PartView()
    begin
        Parts(1, 'B', false, ByBuild(
            'log=[GA GA CA 1GA 1GA 1CA GA CA] row=A',
            'log=[GD GA GD GD CD 1GD 1GD 1CD GD CD] row=D'));
    end;

    [Test]
    procedure G06LastDeleted0Parts()
    begin
        Parts(0, 'D', false, ByBuild(
            'log=[GB GB CB] row=B',
            'log=[GB GA GB GB CB] row=B'));
    end;

    [Test]
    procedure G07LastDeleted1Part()
    begin
        Parts(1, 'D', false, ByBuild(
            'log=[GB GB CB 1GB 1GB 1CB GB CB] row=B',
            'log=[GB GA GB GB CB 1GB 1GB 1CB GB CB] row=B'));
    end;

    [Test]
    procedure G08LastDeleted2Parts()
    begin
        Parts(2, 'D', false, ByBuild(
            'log=[GB GB CB 1GB 1GB 1CB 2GB 2GB 2CB GB CB GB CB] row=B',
            'log=[GB GA GB GB CB 1GB 1GB 1CB 2GB 2GB 2CB GB CB GB CB 1GB 1CB] row=B'));
    end;

    [Test]
    procedure G09LastDeleted0PartsEdit()
    begin
        Parts(0, 'D', true, ByBuild(
            'log=[GB GB CB] row=B',
            'log=[GB GA GB GB CB] row=B'));
    end;

    [Test]
    procedure G10LastDeleted3PartsEdit()
    begin
        Parts(3, 'D', true, ByBuild(
            'log=[GB GB CB 3CD 1CD 2CD 3GB 3GB 3CB 1GB 1GB 1CB 2GB 2GB 2CB GB CB GB CB GB CB] row=B',
            'log=[GB GA GB GB CB 3GB 3GB 3CB 1GB 1GB 1CB 2GB 2GB 2CB GB CB GB CB GB CB 3GB 3CB 3GB 3CB 1GB 1CB] row=B'));
    end;

    [Test]
    procedure G11LastOutOfView0Parts()
    var
        List: TestPage "RVQ G List";
    begin
        // [SCENARIO] The last row is renamed out of the page's filter instead of deleted
        Rows();
        List.OpenEdit();
        List.Filter.SetFilter("No.", '<>ZZ');
        List.GoToKey('D');
        RenameLast();
        List.View().Invoke();
        Assert.AreEqual(
            ByBuild(
                'log=[GB GB CB] row=B',
                'log=[GB GA GB GB CB] row=B'),
            Outcome(Log.Take(), List."No.".Value()), 'G11');
    end;

    [Test]
    procedure G12LastOutOfView1Part()
    var
        List: TestPage "RVQ G One Part List";
    begin
        Rows();
        List.OpenEdit();
        List.Filter.SetFilter("No.", '<>ZZ');
        List.GoToKey('D');
        RenameLast();
        List.View().Invoke();
        Assert.AreEqual(
            ByBuild(
                'log=[GB GB CB 1GB 1GB 1CB GB CB] row=B',
                'log=[GB GA GB GB CB 1GB 1GB 1CB GB CB] row=B'),
            Outcome(Log.Take(), List."No.".Value()), 'G12');
    end;

    [ModalPageHandler]
    procedure LookupHandler(var List: TestPage "RVQ G List")
    begin
        List.GoToKey('B');
        List.View().Invoke();
        ChangeStored();
        Log.Take();
        Seen := 'view=' + List.Txt.Value();
        List.Edit().Invoke();
        Seen += StrSubstNo(' row=%1,%2 ed=%3 log=[%4]', List."No.".Value(), List.Txt.Value(), List.Txt.Editable(), Log.Take());
    end;

    [ModalPageHandler]
    procedure FindHandler(var List: TestPage "RVQ G Find List")
    begin
        List.GoToKey('B');
        List.View().Invoke();
        ChangeStored();
        Log.Take();
        Seen := 'view=' + List.Txt.Value();
        List.Edit().Invoke();
        Seen += StrSubstNo(' row=%1,%2 ed=%3 log=[%4]', List."No.".Value(), List.Txt.Value(), List.Txt.Editable(), Log.Take());
    end;

    [ModalPageHandler]
    procedure TempHandler(var List: TestPage "RVQ G Temp List")
    begin
        List.GoToKey('B');
        List.View().Invoke();
        if ByAction then
            List.Chg.Invoke()
        else
            ChangeStored();
        Log.Take();
        Seen := 'view=' + List.Txt.Value();
        List.Edit().Invoke();
        Seen += StrSubstNo(' row=%1,%2 ed=%3 log=[%4]', List."No.".Value(), List.Txt.Value(), List.Txt.Editable(), Log.Take());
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

    local procedure Rows()
    var
        Row: Record "RVQ G Row";
    begin
        Row.DeleteAll();
        Row.Txt := 'a';
        Row."No." := 'A';
        Row.Insert();
        Row."No." := 'B';
        Row.Insert();
        Row."No." := 'D';
        Row.Insert();
        Log.Take();
    end;

    local procedure ChangeStored()
    var
        Row: Record "RVQ G Row";
    begin
        Row.Get('B');
        Row.Txt := 'changed';
        Row.Modify();
    end;

    local procedure Lookup(OutOfView: Boolean; WithFind: Boolean; Expected: Text)
    var
        Row: Record "RVQ G Row";
        List: Page "RVQ G List";
        FindList: Page "RVQ G Find List";
    begin
        Rows();
        if OutOfView then
            Row.SetRange(Txt, 'a');
        if WithFind then begin
            FindList.LookupMode(true);
            FindList.SetTableView(Row);
            FindList.RunModal();
        end else begin
            List.LookupMode(true);
            List.SetTableView(Row);
            List.RunModal();
        end;
        Assert.AreEqual(Expected, Seen, 'lookup');
    end;

    local procedure Temp(ChangeByAction: Boolean; Expected: Text)
    var
        List: Page "RVQ G Temp List";
    begin
        Rows();
        ByAction := ChangeByAction;
        List.LookupMode(true);
        List.RunModal();
        Assert.AreEqual(Expected, Seen, 'temporary lookup');
    end;

    // The row under the cursor is deleted, then View, or View before the delete and Edit after it
    local procedure Parts(PartCount: Integer; No: Code[10]; ToEdit: Boolean; Expected: Text)
    var
        List0: TestPage "RVQ G List";
        List1: TestPage "RVQ G One Part List";
        List2: TestPage "RVQ G Two Part List";
        List3: TestPage "RVQ G Three Part List";
        Actual: Text;
    begin
        Rows();
        case PartCount of
            0:
                begin
                    List0.OpenEdit();
                    List0.GoToKey(No);
                    if ToEdit then
                        List0.View().Invoke();
                    Delete(No);
                    if ToEdit then
                        List0.Edit().Invoke()
                    else
                        List0.View().Invoke();
                    Actual := Outcome(Log.Take(), List0."No.".Value());
                end;
            1:
                begin
                    List1.OpenEdit();
                    List1.GoToKey(No);
                    if ToEdit then
                        List1.View().Invoke();
                    Delete(No);
                    if ToEdit then
                        List1.Edit().Invoke()
                    else
                        List1.View().Invoke();
                    Actual := Outcome(Log.Take(), List1."No.".Value());
                end;
            2:
                begin
                    List2.OpenEdit();
                    List2.GoToKey(No);
                    if ToEdit then
                        List2.View().Invoke();
                    Delete(No);
                    if ToEdit then
                        List2.Edit().Invoke()
                    else
                        List2.View().Invoke();
                    Actual := Outcome(Log.Take(), List2."No.".Value());
                end;
            3:
                begin
                    List3.OpenEdit();
                    List3.GoToKey(No);
                    if ToEdit then
                        List3.View().Invoke();
                    Delete(No);
                    if ToEdit then
                        List3.Edit().Invoke()
                    else
                        List3.View().Invoke();
                    Actual := Outcome(Log.Take(), List3."No.".Value());
                end;
        end;
        Assert.AreEqual(Expected, Actual, 'gone row');
    end;

    local procedure Delete(No: Code[10])
    var
        Row: Record "RVQ G Row";
    begin
        Row.Get(No);
        Row.Delete();
        Log.Take();
    end;

    local procedure RenameLast()
    var
        Row: Record "RVQ G Row";
    begin
        Row.Get('D');
        Row.Rename('ZZ');
        Log.Take();
    end;

    // Callers pass Log.Take() first: the trace is taken before the row is read
    local procedure Outcome(Trace: Text; RowNo: Text): Text
    begin
        exit(StrSubstNo('log=[%1] row=%2', Trace, RowNo));
    end;
}
