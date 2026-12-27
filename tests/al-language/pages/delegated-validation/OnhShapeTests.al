// A variable control of an OpenNew Document, one fact changed per test. Facts read "n=<rows> [key|description]"
// after the SetValue, then the same after Close.
// Measured on BC 27.5, 28.5 and 29.0 (identical). The expected values are the measured text of the standalone probe
// app. InsertNotAllowed_OpenNewRaises was measured in this form on BC 28.5.
// Scope: in-scope (Cloud-compatible)
// Fixtures used: OnhShapePages.al and OnhShapeTables.al.

codeunit 78664 "ONH Insert Code Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Pinned_NoPart()
    var
        Doc: TestPage "ONH Doc";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure Pinned_LinkedPart()
    var
        Doc: TestPage "ONH Doc Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure OnInsertRecordFalse_NoPart_Error()
    var
        Doc: TestPage "ONH Doc InsFalse";
    begin
        Initialize();
        Commit();
        Doc.OpenNew();
        asserterror Doc.Scan.Value('SCANNED');
        Check('error: Validation error for Field: Scan,  Message = ''The ONH Row does not exist. Identification fields and values: No.=''''''', 'error: ' + GetLastErrorText());
    end;

    [Test]
    procedure OnInsertRecordFalse_LinkedPart_Error()
    var
        Doc: TestPage "ONH Doc InsFalse Part";
    begin
        Initialize();
        Commit();
        Doc.OpenNew();
        asserterror Doc.Scan.Value('SCANNED');
        Check('error: Validation error for Field: Scan,  Message = ''The ONH Row does not exist. Identification fields and values: No.=''''''', 'error: ' + GetLastErrorText());
    end;

    [Test]
    procedure OnNewRecordSetsField_NoPart()
    var
        Doc: TestPage "ONH Doc NewRec";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure OnNewRecordSetsField_LinkedPart()
    var
        Doc: TestPage "ONH Doc NewRec Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure PageExtOnInsertRecord_NoPart()
    var
        Doc: TestPage "ONH Doc PageExt";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure PageExtOnInsertRecord_LinkedPart()
    var
        Doc: TestPage "ONH Doc PageExt Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure PageSubscriberOnInsertRecord_NoPart()
    var
        Doc: TestPage "ONH Doc PageSub";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure PageSubscriberOnInsertRecord_LinkedPart()
    var
        Doc: TestPage "ONH Doc PageSub Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure TableSubscriberOnBeforeInsert_NoPart()
    var
        Doc: TestPage "ONH Doc TabSub";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := FactsSub();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + FactsSub());
    end;

    [Test]
    procedure TableSubscriberOnBeforeInsert_LinkedPart()
    var
        Doc: TestPage "ONH Doc TabSub Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := FactsSub();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + FactsSub());
    end;

    [Test]
    procedure TableExtOnBeforeInsert_NoPart()
    var
        Doc: TestPage "ONH Doc TabExt";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := FactsExt();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + FactsExt());
    end;

    [Test]
    procedure TableExtOnBeforeInsert_LinkedPart()
    var
        Doc: TestPage "ONH Doc TabExt Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := FactsExt();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + FactsExt());
    end;

    [Test]
    procedure TableOnModifyTrigger_NoPart()
    var
        Doc: TestPage "ONH Doc OnModify";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := FactsModify();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + FactsModify());
    end;

    [Test]
    procedure TableOnModifyTrigger_LinkedPart()
    var
        Doc: TestPage "ONH Doc OnModify Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := FactsModify();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + FactsModify());
    end;

    local procedure Initialize()
    var
        Row: Record "ONH Row";
        RowModify: Record "ONH Row Modify";
        RowSub: Record "ONH Row Sub";
        RowExt: Record "ONH Row Ext";
        Line: Record "ONH Line";
    begin
        Row.DeleteAll();
        RowModify.DeleteAll();
        RowSub.DeleteAll();
        RowExt.DeleteAll();
        Line.DeleteAll();
    end;

    local procedure Facts() T: Text
    var
        R: Record "ONH Row";
    begin
        T := 'n=' + Format(R.Count());
        if R.FindSet() then
            repeat
                T += ' [' + R."No." + '|' + R.Description + ']';
            until R.Next() = 0;
    end;

    local procedure FactsModify() T: Text
    var
        R: Record "ONH Row Modify";
    begin
        T := 'n=' + Format(R.Count());
        if R.FindSet() then
            repeat
                T += ' [' + R."No." + '|' + R.Description + ']';
            until R.Next() = 0;
    end;

    local procedure FactsSub() T: Text
    var
        R: Record "ONH Row Sub";
    begin
        T := 'n=' + Format(R.Count());
        if R.FindSet() then
            repeat
                T += ' [' + R."No." + '|' + R.Description + ']';
            until R.Next() = 0;
    end;

    local procedure FactsExt() T: Text
    var
        R: Record "ONH Row Ext";
    begin
        T := 'n=' + Format(R.Count());
        if R.FindSet() then
            repeat
                T += ' [' + R."No." + '|' + R.Description + ']';
            until R.Next() = 0;
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('Expected {%1}. Got {%2}.', Expected, Actual);
    end;
}

codeunit 78665 "ONH Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure PartWithOnAfterGetRecord()
    var
        Doc: TestPage "ONH Doc LineTrigger";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure PartWithPageExtOnAfterGetCurrRecord()
    var
        Doc: TestPage "ONH Doc LineExt";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure PartWithSubscriberOnAfterGetCurrRecord()
    var
        Doc: TestPage "ONH Doc LineSub";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure PartInFactBoxArea()
    var
        Doc: TestPage "ONH Doc FactBox";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure PartWithSourceTableView()
    var
        Doc: TestPage "ONH Doc LineSorted";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure HeaderCompositeKey_LinkedPart()
    var
        Doc: TestPage "ONH Doc Kind Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := FactsKind();
        Doc.Close();
        Check('n=1 [AUTO1|0|SCANNED] closed: n=1 [AUTO1|0|SCANNED]', F + ' closed: ' + FactsKind());
    end;

    [Test]
    procedure LineAlreadyStoredForNewKey()
    var
        Line: Record "ONH Line";
        Doc: TestPage "ONH Doc Part";
        F: Text;
    begin
        Initialize();
        Line."Entry No." := 1;
        Line."Code Field" := 'AUTO1';
        Line.Insert();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts() + ' lines=' + Format(Line.Count());
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] lines=1 closed: n=1 [AUTO1|SCANNED] lines=1', F + ' closed: ' + Facts() + ' lines=' + Format(Line.Count()));
    end;

    [Test]
    procedure HeaderCompositeKey_NoPart()
    var
        Doc: TestPage "ONH Doc Kind";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := FactsKind();
        Doc.Close();
        Check('n=1 [AUTO1|0|SCANNED] closed: n=1 [AUTO1|0|SCANNED]', F + ' closed: ' + FactsKind());
    end;

    [Test]
    procedure OtherRowStoredBeforeOpenNew()
    var
        Row: Record "ONH Row";
        Doc: TestPage "ONH Doc";
        F: Text;
    begin
        Initialize();
        Row."No." := 'OLD';
        Row.Insert();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=2 [AUTO1|SCANNED] [OLD|] closed: n=2 [AUTO1|SCANNED] [OLD|]', F + ' closed: ' + Facts());
    end;

    local procedure Initialize()
    var
        Row: Record "ONH Row";
        RowKind: Record "ONH Row Kind";
        Line: Record "ONH Line";
    begin
        Row.DeleteAll();
        RowKind.DeleteAll();
        Line.DeleteAll();
    end;

    local procedure Facts() T: Text
    var
        R: Record "ONH Row";
    begin
        T := 'n=' + Format(R.Count());
        if R.FindSet() then
            repeat
                T += ' [' + R."No." + '|' + R.Description + ']';
            until R.Next() = 0;
    end;

    local procedure FactsKind() T: Text
    var
        R: Record "ONH Row Kind";
    begin
        T := 'n=' + Format(R.Count());
        if R.FindSet() then
            repeat
                T += ' [' + R."No." + '|' + Format(R.Kind) + '|' + R.Description + ']';
            until R.Next() = 0;
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('Expected {%1}. Got {%2}.', Expected, Actual);
    end;
}

codeunit 78666 "ONH Call Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure KeyReadBeforeSetValue()
    var
        Doc: TestPage "ONH Doc";
        Read: Text;
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Read := Doc.No.Value();
        Doc.Scan.Value('SCANNED');
        F := 'read={' + Read + '} ' + Facts();
        Doc.Close();
        Check('read={} n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure SecondSetValueAfterInsert()
    var
        Doc: TestPage "ONH Doc";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        Doc.Scan.Value('AGAIN');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|AGAIN] closed: n=1 [AUTO1|AGAIN]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure SecondFieldControlInGroup()
    var
        Doc: TestPage "ONH Doc TwoFields";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure OnValidateWithoutRec_SetValue()
    var
        Doc: TestPage "ONH Doc Harmless";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.SetValue('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|] closed: n=1 [AUTO1|]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure InsertNotAllowed_OpenNewRaises()
    var
        Doc: TestPage "ONH Doc NoInsert";
        Expected: Text;
    begin
        // [SCENARIO] OpenNew itself raises on a page with InsertAllowed = false. The rest of the text names the running app.
        Initialize();
        Commit();
        asserterror Doc.OpenNew();
        Expected := 'Sorry, the current permissions prevented the action. (Page 78476 ONH Doc NoInsert Insert:';
        Check(Expected, CopyStr(GetLastErrorText(), 1, StrLen(Expected)));
    end;

    [Test]
    procedure DelayedInsert_Error()
    var
        Doc: TestPage "ONH Doc Delayed";
    begin
        Initialize();
        Commit();
        Doc.OpenNew();
        asserterror Doc.Scan.Value('SCANNED');
        Check('error: Validation error for Field: Scan,  Message = ''The ONH Row does not exist. Identification fields and values: No.=''''''', 'error: ' + GetLastErrorText());
    end;

    [Test]
    procedure CardWithModifyingValidate()
    var
        Doc: TestPage "ONH Card Modify";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.Value('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|SCANNED] closed: n=1 [AUTO1|SCANNED]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure VariableFirst_OnValidateWithoutRec()
    var
        Doc: TestPage "ONH Doc Harmless First";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.SetValue('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=0 closed: n=0', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure VariableFirst_NoTrigger()
    var
        Doc: TestPage "ONH Doc Plain First";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.SetValue('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=0 closed: n=0', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure NoTrigger_PageTriggers()
    var
        Doc: TestPage "ONH Doc Plain Triggers";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.SetValue('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|] closed: n=1 [AUTO1|]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure NoTrigger_TableFieldOnValidate()
    var
        Doc: TestPage "ONH Doc Plain FieldVal";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.SetValue('SCANNED');
        F := FactsFieldVal();
        Doc.Close();
        Check('n=1 [AUTO1|] closed: n=1 [AUTO1|]', F + ' closed: ' + FactsFieldVal());
    end;

    [Test]
    procedure NoTrigger_NoPart()
    var
        Doc: TestPage "ONH Doc Plain";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.SetValue('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|] closed: n=1 [AUTO1|]', F + ' closed: ' + Facts());
    end;

    [Test]
    procedure NoTrigger_LinkedPart()
    var
        Doc: TestPage "ONH Doc Plain Part";
        F: Text;
    begin
        Initialize();
        Doc.OpenNew();
        Doc.Scan.SetValue('SCANNED');
        F := Facts();
        Doc.Close();
        Check('n=1 [AUTO1|] closed: n=1 [AUTO1|]', F + ' closed: ' + Facts());
    end;

    local procedure Initialize()
    var
        Row: Record "ONH Row";
        RowFieldVal: Record "ONH Row FieldVal";
        Line: Record "ONH Line";
    begin
        Row.DeleteAll();
        RowFieldVal.DeleteAll();
        Line.DeleteAll();
    end;

    local procedure Facts() T: Text
    var
        R: Record "ONH Row";
    begin
        T := 'n=' + Format(R.Count());
        if R.FindSet() then
            repeat
                T += ' [' + R."No." + '|' + R.Description + ']';
            until R.Next() = 0;
    end;

    local procedure FactsFieldVal() T: Text
    var
        R: Record "ONH Row FieldVal";
    begin
        T := 'n=' + Format(R.Count());
        if R.FindSet() then
            repeat
                T += ' [' + R."No." + '|' + R.Description + ']';
            until R.Next() = 0;
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('Expected {%1}. Got {%2}.', Expected, Actual);
    end;
}
