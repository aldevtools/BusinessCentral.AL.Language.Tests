// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-movedto-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 61182 "LT MV XA Trigger Row", 61183 "LT MV XA Extra Row" and 61172
//   "LT MV XA Type Row", live in cross-app fixture A (MvXaShapeTables.al) and declared again as Moved stubs (MovedTo = fixture A)
//   in cross-app fixture B (MvXbShapeStubs.al), each stub changed in one fact against its live table
// Probe: al-runner PR 10276, review finding H1. Neighbors of the pinned pair (MvMovedTableTests.al), one fact changed per test.
//   This app depends on both fixture apps, and every name resolves to the live table of fixture A: the stub's own OnInsert does not
//   run on Insert(true); a field only the stub declares is not part of the table (RecordRef sees the live fields, and naming the
//   field does not compile: must-not-compile case 4123); a stub field of another type (Code[20]) does not change the live field
//   (Text[30], the value keeps its case). An app that depends on fixture B only cannot name a Moved table at all (AL0797,
//   must-not-compile cases 4120 to 4122).
// BC versions: 27, 28, 29

codeunit 70025 "MV Moved Stub Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure StubOwnOnInsert_InsertTrue_LiveTableRuns()
    var
        Row: Record "LT MV XA Trigger Row";
        Row2: Record "LT MV XA Trigger Row";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Row.Id := 7;
        Row.Name := 'alpha';
        Row.Insert(true);
        Observer.Observe('nameAfterInsert', Row.Name);
        Observer.Observe('get', Format(Row2.Get(7)) + ':' + Row2.Name);
        RecRef.Open(61182);
        Observer.Observe('recRefCount', Format(RecRef.Count()));
        Observer.Observe('recRefFind', Format(RecRef.FindFirst()));
        Observer.Observe('recRefName', Format(RecRef.Field(2).Value()));
        RecRef.Close();
        Observer.Expect('nameAfterInsert', 'alpha');
        Observer.Expect('get', 'Yes:alpha');
        Observer.Expect('recRefCount', '1');
        Observer.Expect('recRefFind', 'Yes');
        Observer.Expect('recRefName', 'alpha');
        Observer.Verify();
    end;

    [Test]
    procedure StubExtraField_RecordRef_LiveFields()
    var
        Row: Record "LT MV XA Extra Row";
        Row2: Record "LT MV XA Extra Row";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Row.Id := 7;
        Row.Name := 'alpha';
        Row.Insert(true);
        Observer.Observe('get', Format(Row2.Get(7)) + ':' + Row2.Name);
        RecRef.Open(61183);
        Observer.Observe('recRefFieldCount', Format(RecRef.FieldCount()));
        Observer.Observe('recRefFieldExist3', Format(RecRef.FieldExist(3)));
        Observer.Observe('recRefCount', Format(RecRef.Count()));
        Observer.Observe('recRefFind', Format(RecRef.FindFirst()));
        Observer.Observe('recRefName', Format(RecRef.Field(2).Value()));
        RecRef.Close();
        Observer.Expect('get', 'Yes:alpha');
        Observer.Expect('recRefFieldCount', '2');
        Observer.Expect('recRefFieldExist3', 'No');
        Observer.Expect('recRefCount', '1');
        Observer.Expect('recRefFind', 'Yes');
        Observer.Expect('recRefName', 'alpha');
        Observer.Verify();
    end;

    [Test]
    procedure StubOtherFieldType_Name_LiveType()
    var
        Row: Record "LT MV XA Type Row";
        Row2: Record "LT MV XA Type Row";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Row.Id := 7;
        Row.Name := 'alpha';
        Row.Insert(true);
        Observer.Observe('nameAfterInsert', Row.Name);
        Observer.Observe('nameMaxLen', Format(MaxStrLen(Row.Name)));
        Observer.Observe('get', Format(Row2.Get(7)) + ':' + Row2.Name);
        RecRef.Open(61172);
        Observer.Observe('recRefFind', Format(RecRef.FindFirst()));
        Observer.Observe('recRefNameType', Format(RecRef.Field(2).Type()));
        Observer.Observe('recRefNameLen', Format(RecRef.Field(2).Length()));
        Observer.Observe('recRefName', Format(RecRef.Field(2).Value()));
        RecRef.Close();
        Observer.Expect('nameAfterInsert', 'alpha');
        Observer.Expect('nameMaxLen', '30');
        Observer.Expect('get', 'Yes:alpha');
        Observer.Expect('recRefFind', 'Yes');
        Observer.Expect('recRefNameType', 'Text');
        Observer.Expect('recRefNameLen', '30');
        Observer.Expect('recRefName', 'alpha');
        Observer.Verify();
    end;
}
