// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in G1ShapesObjects.al (enum 84450, tables 84450 to 84452, codeunit 84453)
// local object: a filter in group 1 stays on the table for the session, so no shared fixture table is used; the tests commit
// Area: calls made while a table has a filter in filter group 1 (the set), or calls that make one. Two set kinds: a stored field
//   (codeunit 84454) and a lookup FlowField (codeunit 84455). Rows 1 to 6 (Tag and Amount equal Id); the set "Kind other than B and
//   C" leaves 135 on the stored field and 245 on the lookup field. Call codes: C1 Consistent and record links, C2 temporary
//   RecordRef, C3 TransferFields, C4 Next, C5 CopyFilter into group 1, C6 SetView and SetRecFilter in group 1, C7 Copy and
//   CopyFilters, C8 the setting variable passed by value, C9 RecordId and LoadFields.
// Every test takes back the set of both tables before the call and after it, and asserts both times that fresh variables see all
//   six rows with no group 1 filter. "No set yet" in a test name means none at that moment (taken back, or never made).
// Expected text: the parts in call order, each starting with '|': r = a returned value; val = Id,Tag,Kind,Amount; f0 / f1 = the
//   variable's filters in its own group and in group 1; n = its Count and rows; of0, of1, on, o3 = the same for the other table;
//   loop = the Ids Next walked; after / caller = the callee's caller and the passed variable; 3 = Count and rows of a fresh
//   variable; s = rows of the variable that made the set; t = rows of the temporary RecordRef without the set; w = all stored
//   rows with no set (with (Tag;Amount) where they differ from Id).
// Not measured: exist and FlowFilter set kinds for these calls; CopyFilter or SetView in group 1 through a temporary variable; a
//   temporary RecordRef's RecordId for a row the set excludes; page, report and XmlPort readers.
// BC versions: measured on 28.5

codeunit 84454 "REC G1T Stored Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Calls: Codeunit "REC G1T Calls";
        Assert: Codeunit Assert;

    local procedure Check(Call: Text; Expected: Text)
    var
        Seen: Text;
    begin
        Calls.Setup();
        Assert.AreEqual('[]6:123456 []6:123456', Calls.State(), 'no set before ' + Call);
        Seen := Calls.Run(Call, 'S');
        Assert.AreEqual('[]6:123456 []6:123456', Calls.State(), 'the set is removed after ' + Call);
        Assert.AreEqual(Expected, Seen, Call);
    end;

    [Test]
    procedure Record_ConsistentTrue_UnderStoredSet_SetKept()
    begin
        Check('C1ConsistentTrue', '|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_ConsistentFalseThenTrue_UnderStoredSet_SetKept()
    begin
        Check('C1ConsistentFalse', '|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_DeleteLink_RowOutsideStoredSet_OtherLinkStays()
    begin
        Check('C1DeleteLink', '|r Yes|val 6,6,C,6|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_DeleteLink_NoRowRead_UnderStoredSet()
    begin
        Check('C1DeleteLinkNoRow', '|r No|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_CopyLinks_ToRowOutsideStoredSet_Copies()
    begin
        Check('C1CopyLinks', '|r Yes|val 6,6,C,6|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_CopyLinks_FromSettingVariable_UnderStoredSet_Copies()
    begin
        Check('C1CopyLinksFromHolder', '|r Yes|val 6,6,C,6|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure TempRecordRef_CountAndFindSet_UnderStoredSet_SeesSetRows()
    begin
        Check('C2None', '|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_SetRange_UnderStoredSet_AddsToSet()
    begin
        Check('C2SetRange', '|f0 Id: 2..5|f1 Kind: <>B&<>C|n 2:35|3 3:135|s 135|t 2345|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_FindSet_UnderStoredSet_FirstSetRow()
    begin
        Check('C2FindSet', '|r Yes|r 1|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_Count_UnderStoredSet_CountsSetRows()
    begin
        Check('C2Count', '|r 3|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_Insert_UnderStoredSet_InsertsOutsideSetToo()
    begin
        Check('C2Insert', '|r Yes|r Yes|r 8|f0 |f1 Kind: <>B&<>C|n 4:1357|3 3:135|s 135|t 12345678|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_GetAndDeleteByKey_UnderStoredSet_IgnoreSet()
    begin
        Check('C2Delete', '|r Yes|r 6|r Yes|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|t 12345|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_DeleteAll_UnderStoredSet_RemovesOnlySetRows()
    begin
        Check('C2DeleteAll', '|f0 |f1 Kind: <>B&<>C|n 0:|3 3:135|s 135|t 246|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_FieldValueAndGet_UnderStoredSet_IgnoreSet()
    begin
        Check('C2FieldValue', '|r 1|r 60|r Yes|r 6|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_SetTableToTemporary_UnderStoredSet()
    begin
        Check('C2SetTableTemp', '|r Yes|val 1,1,A,1|f0 |f1 Kind: <>B&<>C|n 0:|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_SetTableToDatabaseRecord_UnderStoredSet()
    begin
        Check('C2SetTableDb', '|r Yes|val 1,1,A,1|f0 |f1 Kind: <>B&<>C|n 3:135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_GetTableFromTemporary_UnderStoredSet_SetApplies()
    begin
        Check('C2GetTable', '|r Yes|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_FromFilteredSource_StoredSetUnchanged()
    begin
        Check('C3FromFiltered', '|val 3,3,A,3|f0 Id: 2..4|f1 Kind: <>B&<>C|n 1:3|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_FromSettingVariable_StoredSetUnchanged()
    begin
        Check('C3FromHolder', '|val 6,6,C,6|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_IntoFilteredTarget_StoredSetUnchanged()
    begin
        Check('C3IntoFiltered', '|val 6,6,C,6|f0 Id: 2..4|f1 Kind: <>B&<>C|n 1:3|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_IntoFilteredTargetNoInit_StoredSetUnchanged()
    begin
        Check('C3IntoFilteredNoInit', '|val 0,6,C,6|f0 Id: 2..4|f1 Kind: <>B&<>C|n 1:3|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_FromOtherTableWithStoredSet_BothSetsUnchanged()
    begin
        Check('C3FromOtherSet', '|val 5,5,A,5|of0 Id: 2..6|of1 Kind: <>B&<>C|on 2:35|o3 3:135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_FromFilteredTemporary_StoredSetUnchanged()
    begin
        Check('C3FromTempFiltered', '|val 6,6,C,6|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_StoredSetMadeAfterFindSet_Applies()
    begin
        Check('C4BeforeFindSet', '|r Yes|loop 135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_StoredSetMadeAfterFind_Applies()
    begin
        Check('C4BeforeFind', '|r Yes|loop 135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_StoredSetMadeAfterFindFirst_Applies()
    begin
        Check('C4BeforeFindFirst', '|r Yes|loop 135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_NextBackwards_StoredSetMadeAfterFindLast_Applies()
    begin
        Check('C4BeforeFindLast', '|r Yes|loop 6531|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure RecordRef_Next_StoredSetMadeAfterFindSet_Applies()
    begin
        Check('C4BeforeRef', '|r Yes|loop 135|f0 |f1 Kind: <>B&<>C|n 3:135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure TempRecord_Next_StoredSetMadeAfterFindSet_Applies()
    begin
        Check('C4BeforeTemp', '|r Yes|loop 135|f0 |f1 Kind: <>B&<>C|n 3:135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_StoredSetTakenBackAfterFindSet_Gone()
    begin
        Check('C4TakeBackFindSet', '|r Yes|loop 123456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_Next_StoredSetTakenBackAfterFindFirst_Gone()
    begin
        Check('C4TakeBackFindFirst', '|r Yes|loop 123456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_NextBackwards_StoredSetTakenBackAfterFindLast_Gone()
    begin
        Check('C4TakeBackFindLast', '|r Yes|loop 54321|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_Next_StoredSetTakenBackAfterFindSet_Gone()
    begin
        Check('C4TakeBackRef', '|r Yes|loop 123456|f0 |f1 |n 6:123456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_Next_AfterAssignOfRowOutsideStoredSet_WalksSet()
    begin
        Check('C4AssignGetOutside', '|loop 35|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_AfterAssignFromFindSet_UnderStoredSet()
    begin
        Check('C4AssignFindSet', '|loop 135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_AfterAssignPositionedBeforeStoredSet()
    begin
        Check('C4AssignPositionedBefore', '|loop 135|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_AfterAssignFromSettingVariable_UnderStoredSet()
    begin
        Check('C4AssignFromHolder', '|loop 35|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_AssignAfterOwnFindSet_UnderStoredSet()
    begin
        Check('C4AssignAfterOwnFind', '|r Yes|loop 35|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Next_FromKeyValueOnly_UnderStoredSet()
    begin
        Check('C4KeyOnlyNext', '|loop 35|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OfReader_AddsToStoredSet()
    begin
        Check('C5SameTable', '|f0 |f1 Tag: 2..5, Kind: <>B&<>C|n 2:35|3 2:35|s 35|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1_NoSetYet_CreatesSet_StoredRun()
    begin
        Check('C5NoSetSame', '|f0 |f1 Tag: 2..5|n 4:2345|3 4:2345|s 2345|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OfOtherTableWithStoredSet_WritesThatSet()
    begin
        Check('C5OtherWithSet', '|of0 |of1 Tag: 2..5, Kind: <>B&<>C|on 2:35|o3 2:35|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OfOtherTableNoSet_CreatesSet_StoredSetElsewhere()
    begin
        Check('C5OtherNoSet', '|of0 |of1 Tag: 2..5|on 4:2345|o3 4:2345|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OntoStoredSetField_ReplacesFilter()
    begin
        Check('C5SetField', '|f0 |f1 Kind: A..B|n 5:12345|3 5:12345|s 12345|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_UnfilteredSourceOntoStoredSetField_RemovesSet()
    begin
        Check('C5SetFieldFromUnfiltered', '|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OfSettingVariable_AddsToStoredSet()
    begin
        Check('C5HolderTarget', '|f0 |f1 Tag: 2..5, Kind: <>B&<>C|n 2:35|3 2:35|s 35|w 123456');
    end;

    [Test]
    procedure Record_SetViewInGroup1_BySettingVariable_AddsToStoredSet()
    begin
        Check('C6HolderSetView', '|f0 |f1 Tag: 2..5, Kind: <>B&<>C|n 2:35|3 2:35|s 35|w 123456');
    end;

    [Test]
    procedure Record_SetViewEmptyInGroup1_BySettingVariable_StoredSetUnchanged()
    begin
        Check('C6HolderSetViewEmpty', '|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_SetViewInGroup1_OnStoredSetField_ReplacesFilter()
    begin
        Check('C6HolderSetViewSetField', '|f0 |f1 Kind: A|B|n 5:12345|3 5:12345|s 12345|w 123456');
    end;

    [Test]
    procedure Record_SetRecFilterInGroup1_BySettingVariable_AddsToStoredSet()
    begin
        Check('C6HolderSetRecFilter', '|f0 |f1 Id: 2, Kind: <>B&<>C|n 0:|3 0:|s |w 123456');
    end;

    [Test]
    procedure Record_SetViewInGroup1_NoSetYet_CreatesSet_StoredRun()
    begin
        Check('C6NoSetSetView', '|f0 |f1 Tag: 2..5|n 4:2345|f0 |f1 Tag: 2..5|n 4:2345|3 4:2345|s 2345|w 123456');
    end;

    [Test]
    procedure Record_SetViewEmptyInGroup1_NoSetYet_MakesNone_StoredRun()
    begin
        Check('C6NoSetSetViewEmpty', '|f0 |f1 |n 6:123456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_SetRecFilterInGroup1_NoSetYet_CreatesSet_StoredRun()
    begin
        Check('C6NoSetSetRecFilter', '|f0 |f1 Id: 2|n 1:2|f0 |f1 Id: 2|n 1:2|3 1:2|s 2|w 123456');
    end;

    [Test]
    procedure RecordRef_SetViewInGroup1_NoSetYet_CreatesSet_StoredRun()
    begin
        Check('C6NoSetRefSetView', '|f0 |f1 Tag: 2..5|n 4:2345|f0 |f1 Tag: 2..5|n 4:2345|3 4:2345|s 2345|w 123456');
    end;

    [Test]
    procedure Record_SetViewInGroup1_NoSetYet_ThenTakenBack_StoredRun()
    begin
        Check('C6NoSetViewThenTakeBack', '|f0 |f1 |n 6:123456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_Copy_FromSettingVariable_UnderStoredSet()
    begin
        Check('C7CopyHolder', '|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_CopyFilters_FromSettingVariable_UnderStoredSet()
    begin
        Check('C7CopyFiltersHolder', '|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_Copy_FromSettingVariable_ThenStoredSetTakenBack_TargetKeepsNone()
    begin
        Check('C7CopyHolderTakeBack', '|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_CopyFilters_FromSettingVariable_ThenStoredSetTakenBack_TargetKeepsNone()
    begin
        Check('C7CopyFiltersHolderTakeBack', '|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_Copy_FromSecondVariableWithGroup1Filter_UnderStoredSet()
    begin
        Check('C7CopySecond', '|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|w 123456');
    end;

    [Test]
    procedure Record_CopyFilters_FromSecondVariableWithGroup1Filter_UnderStoredSet()
    begin
        Check('C7CopyFiltersSecond', '|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|w 123456');
    end;

    [Test]
    procedure Record_Copy_FromTemporaryWithGroup1Filter_WritesStoredSet()
    begin
        Check('C7CopyTempSource', '|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|w 123456');
    end;

    [Test]
    procedure Record_CopyFilters_FromTemporaryWithGroup1Filter_WritesStoredSet()
    begin
        Check('C7CopyFiltersTempSource', '|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|w 123456');
    end;

    [Test]
    procedure TempRecord_Copy_FromTemporaryWithGroup1Filter_UnderStoredSet()
    begin
        Check('C7CopyTempTemp', '|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|w 123456');
    end;

    [Test]
    procedure TempRecord_CopyFilters_FromTemporaryWithGroup1Filter_UnderStoredSet()
    begin
        Check('C7CopyFiltersTempTemp', '|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|w 123456');
    end;

    [Test]
    procedure TempRecord_Group1Filter_NoSetYet_WritesDatabaseSet_StoredRun()
    begin
        Check('C7NoSetTempSource', '|f0 |f1 Tag: 2..4|n 3:234|f0 |f1 Tag: 2..4|n 3:234|3 3:234|s 234|w 123456');
    end;

    [Test]
    procedure Record_ByValue_Callee_SeesStoredSet()
    begin
        Check('C8Callee', '|f0 |f1 Kind: <>B&<>C|n 3:135|after|f0 |f1 Kind: <>B&<>C|n 3:135|caller|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_ByValue_CalleeGroup0Filter_StaysLocal_UnderStoredSet()
    begin
        Check('C8CalleeGroup0', '|f0 Tag: 2..4|f1 Kind: <>B&<>C|n 1:3|after|f0 |f1 Kind: <>B&<>C|n 3:135|caller|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_ByValue_CalleeGroup1SetRange_ChangesStoredSetForAll()
    begin
        Check('C8CalleeGroup1Add', '|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|after|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|caller|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|w 123456');
    end;

    [Test]
    procedure Record_ByValue_CalleeTakesBackStoredSet_ForAll()
    begin
        Check('C8CalleeTakeBack', '|f0 |f1 |n 6:123456|3 6:123456|s 123456|after|f0 |f1 |n 6:123456|caller|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_ByValue_CalleeReset_KeepsStoredSet()
    begin
        Check('C8CalleeReset', '|f0 |f1 Kind: <>B&<>C|n 3:135|after|f0 |f1 Kind: <>B&<>C|n 3:135|caller|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_ByValue_SettingVariableTakesBackStoredSet_CalleeSeesAll()
    begin
        Check('C8CalleeHolderTakesBack', '|f0 |f1 |n 6:123456|after|f0 |f1 |n 6:123456|caller|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_GetTable_UnderStoredSet()
    begin
        Check('C8GetTable', '|f0 |f1 Kind: <>B&<>C|n 3:135|after|f0 |f1 Kind: <>B&<>C|n 3:135|caller|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_SetTable_UnderStoredSet()
    begin
        Check('C8SetTable', '|f0 |f1 Kind: <>B&<>C|n 3:135|after|f0 |f1 Kind: <>B&<>C|n 3:135|caller|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_GetTableThenStoredSetTakenBack_Gone()
    begin
        Check('C8GetTableTakeBack', '|f0 |f1 |n 6:123456|after|f0 |f1 |n 6:123456|caller|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_SetTableThenStoredSetTakenBack_CopyKeepsNone()
    begin
        Check('C8SetTableTakeBack', '|f0 |f1 |n 6:123456|after|f0 |f1 |n 6:123456|caller|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_Group1SetRange_ChangesStoredSetForAll()
    begin
        Check('C8RefGroup1Add', '|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|after|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|caller|f0 |f1 Tag: 2..4, Kind: <>B&<>C|n 1:3|3 1:3|s 3|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_SetTableIntoCopy_UnderStoredSet()
    begin
        Check('C8SetTableIntoCopy', '|r Yes|val 1,1,A,1|f0 |f1 Kind: <>B&<>C|n 3:135|after|f0 |f1 Kind: <>B&<>C|n 3:135|caller|f0 |f1 Kind: <>B&<>C|n 3:135|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure RecordRef_RecordId_AfterFindFirst_UnderStoredSet_FirstSetRow()
    begin
        Check('C9RefRecordId', '|r Yes|r G1T Row: 1|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure TempRecordRef_RecordId_AfterFindFirst_UnderStoredSet()
    begin
        Check('C9TempRefRecordId', '|r Yes|r G1T Row: 6|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_LoadFields_RowOutsideStoredSet_ReturnsTrue()
    begin
        Check('C9LoadFields', '|r Yes|r Yes|r Yes|val 6,6,C,6|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_SetLoadFields_GetOutsideStoredSet_Succeeds()
    begin
        Check('C9SetLoadFields', '|r Yes|r Yes|val 6,6,C,6|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_SetLoadFields_AfterGet_UnderStoredSet()
    begin
        Check('C9SetLoadFieldsAfterGet', '|r Yes|r Yes|r Yes|val 6,6,C,6|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure Record_JitLoad_RowOutsideStoredSet_Loads()
    begin
        Check('C9JitLoad', '|r Yes|r 6|r Yes|val 6,6,C,6|3 3:135|s 135|w 123456');
    end;

    [Test]
    procedure RecordRef_SetLoadFieldsGetLoadFields_RowOutsideStoredSet_ReturnsTrue()
    begin
        Check('C9RefLoadFields', '|r Yes|r Yes|r 6|3 3:135|s 135|w 123456');
    end;
}

codeunit 84455 "REC G1T Lookup Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Calls: Codeunit "REC G1T Calls";
        Assert: Codeunit Assert;

    local procedure Check(Call: Text; Expected: Text)
    var
        Seen: Text;
    begin
        Calls.Setup();
        Assert.AreEqual('[]6:123456 []6:123456', Calls.State(), 'no set before ' + Call);
        Seen := Calls.Run(Call, 'L');
        Assert.AreEqual('[]6:123456 []6:123456', Calls.State(), 'the set is removed after ' + Call);
        Assert.AreEqual(Expected, Seen, Call);
    end;

    [Test]
    procedure Record_ConsistentTrue_UnderLookupSet_SetKept()
    begin
        Check('C1ConsistentTrue', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_ConsistentFalseThenTrue_UnderLookupSet_SetKept()
    begin
        Check('C1ConsistentFalse', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_DeleteLink_RowOutsideLookupSet_OtherLinkStays()
    begin
        Check('C1DeleteLink', '|r Yes|val 6,6,C,6|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_DeleteLink_NoRowRead_UnderLookupSet()
    begin
        Check('C1DeleteLinkNoRow', '|r No|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_CopyLinks_ToRowOutsideLookupSet_Copies()
    begin
        Check('C1CopyLinks', '|r Yes|val 6,6,C,6|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_CopyLinks_FromSettingVariable_UnderLookupSet_Copies()
    begin
        Check('C1CopyLinksFromHolder', '|r Yes|val 6,6,C,6|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure TempRecordRef_CountAndFindSet_UnderLookupSet_SeesSetRows()
    begin
        Check('C2None', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_SetRange_UnderLookupSet_AddsToSet()
    begin
        Check('C2SetRange', '|f0 Id: 2..5|f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 2345|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_FindSet_UnderLookupSet_FirstSetRow()
    begin
        Check('C2FindSet', '|r Yes|r 2|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_Count_UnderLookupSet_CountsSetRows()
    begin
        Check('C2Count', '|r 3|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_Insert_UnderLookupSet_InsertsOutsideSetToo()
    begin
        Check('C2Insert', '|r Yes|r Yes|r 8|f0 |f1 Lookup Kind: <>B&<>C|n 4:2457|3 3:245|s 245|t 12345678|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_GetAndDeleteByKey_UnderLookupSet_IgnoreSet()
    begin
        Check('C2Delete', '|r Yes|r 6|r Yes|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 12345|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_DeleteAll_UnderLookupSet_RemovesOnlySetRows()
    begin
        Check('C2DeleteAll', '|f0 |f1 Lookup Kind: <>B&<>C|n 0:|3 3:245|s 245|t 136|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_FieldValueAndGet_UnderLookupSet_IgnoreSet()
    begin
        Check('C2FieldValue', '|r 1|r 60|r Yes|r 6|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_SetTableToTemporary_UnderLookupSet()
    begin
        Check('C2SetTableTemp', '|r Yes|val 2,2,B,2|f0 |f1 Lookup Kind: <>B&<>C|n 0:|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure TempRecordRef_SetTableToDatabaseRecord_UnderLookupSet()
    begin
        Check('C2SetTableDb', '|r Yes|val 2,2,B,2|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_GetTableFromTemporary_UnderLookupSet_SetApplies()
    begin
        Check('C2GetTable', '|r Yes|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|t 123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_FromFilteredSource_LookupSetUnchanged()
    begin
        Check('C3FromFiltered', '|val 4,4,B,4|f0 Id: 2..4|f1 Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_FromSettingVariable_LookupSetUnchanged()
    begin
        Check('C3FromHolder', '|val 6,6,C,6|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_IntoFilteredTarget_LookupSetUnchanged()
    begin
        Check('C3IntoFiltered', '|val 6,6,C,6|f0 Id: 2..4|f1 Lookup Kind: <>B&<>C|n 2:24|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_IntoFilteredTargetNoInit_LookupSetUnchanged()
    begin
        Check('C3IntoFilteredNoInit', '|val 0,6,C,6|f0 Id: 2..4|f1 Lookup Kind: <>B&<>C|n 2:24|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_FromOtherTableWithLookupSet_BothSetsUnchanged()
    begin
        Check('C3FromOtherSet', '|val 5,5,A,5|of0 Id: 2..6|of1 Lookup Kind: <>B&<>C|on 3:245|o3 3:245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_TransferFields_FromFilteredTemporary_LookupSetUnchanged()
    begin
        Check('C3FromTempFiltered', '|val 6,6,C,6|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_LookupSetMadeAfterFindSet_Applies()
    begin
        Check('C4BeforeFindSet', '|r Yes|loop 1245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_LookupSetMadeAfterFind_Applies()
    begin
        Check('C4BeforeFind', '|r Yes|loop 1245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_LookupSetMadeAfterFindFirst_Applies()
    begin
        Check('C4BeforeFindFirst', '|r Yes|loop 1245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_NextBackwards_LookupSetMadeAfterFindLast_Applies()
    begin
        Check('C4BeforeFindLast', '|r Yes|loop 6542|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure RecordRef_Next_LookupSetMadeAfterFindSet_Applies()
    begin
        Check('C4BeforeRef', '|r Yes|loop 1245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure TempRecord_Next_LookupSetMadeAfterFindSet_Applies()
    begin
        Check('C4BeforeTemp', '|r Yes|loop 1245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_LookupSetTakenBackAfterFindSet_Gone()
    begin
        Check('C4TakeBackFindSet', '|r Yes|loop 23456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_Next_LookupSetTakenBackAfterFindFirst_Gone()
    begin
        Check('C4TakeBackFindFirst', '|r Yes|loop 23456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_NextBackwards_LookupSetTakenBackAfterFindLast_Gone()
    begin
        Check('C4TakeBackFindLast', '|r Yes|loop 54321|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_Next_LookupSetTakenBackAfterFindSet_Gone()
    begin
        Check('C4TakeBackRef', '|r Yes|loop 23456|f0 |f1 |n 6:123456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_Next_AfterAssignOfRowOutsideLookupSet_WalksSet()
    begin
        Check('C4AssignGetOutside', '|loop 345|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_AfterAssignFromFindSet_UnderLookupSet()
    begin
        Check('C4AssignFindSet', '|loop 245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_AfterAssignPositionedBeforeLookupSet()
    begin
        Check('C4AssignPositionedBefore', '|loop 1245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_AfterAssignFromSettingVariable_UnderLookupSet()
    begin
        Check('C4AssignFromHolder', '|loop 345|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_AssignAfterOwnFindSet_UnderLookupSet()
    begin
        Check('C4AssignAfterOwnFind', '|r Yes|loop 345|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Next_FromKeyValueOnly_UnderLookupSet()
    begin
        Check('C4KeyOnlyNext', '|loop 345|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OfReader_AddsToLookupSet()
    begin
        Check('C5SameTable', '|f0 |f1 Tag: 2..5, Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1_NoSetYet_CreatesSet_LookupRun()
    begin
        Check('C5NoSetSame', '|f0 |f1 Tag: 2..5|n 4:2345|3 4:2345|s 2345|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OfOtherTableWithLookupSet_WritesThatSet()
    begin
        Check('C5OtherWithSet', '|of0 |of1 Tag: 2..5, Lookup Kind: <>B&<>C|on 3:245|o3 3:245|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OfOtherTableNoSet_CreatesSet_LookupSetElsewhere()
    begin
        Check('C5OtherNoSet', '|of0 |of1 Tag: 2..5|on 4:2345|o3 4:2345|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OntoLookupSetField_ReplacesFilter()
    begin
        Check('C5SetField', '|f0 |f1 Lookup Kind: A..B|n 5:12456|3 5:12456|s 12456|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_UnfilteredSourceOntoLookupSetField_RemovesSet()
    begin
        Check('C5SetFieldFromUnfiltered', '|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_CopyFilter_IntoGroup1OfSettingVariable_AddsToLookupSet()
    begin
        Check('C5HolderTarget', '|f0 |f1 Tag: 2..5, Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_SetViewInGroup1_BySettingVariable_AddsToLookupSet()
    begin
        Check('C6HolderSetView', '|f0 |f1 Tag: 2..5, Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_SetViewEmptyInGroup1_BySettingVariable_LookupSetUnchanged()
    begin
        Check('C6HolderSetViewEmpty', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_SetViewInGroup1_OnLookupSetField_ReplacesFilter()
    begin
        Check('C6HolderSetViewSetField', '|f0 |f1 Lookup Kind: A|B|n 5:12456|3 5:12456|s 12456|w 123456');
    end;

    [Test]
    procedure Record_SetRecFilterInGroup1_BySettingVariable_AddsToLookupSet()
    begin
        Check('C6HolderSetRecFilter', '|f0 |f1 Id: 2, Lookup Kind: <>B&<>C|n 1:2|3 1:2|s 2|w 123456');
    end;

    [Test]
    procedure Record_SetViewInGroup1_NoSetYet_CreatesSet_LookupRun()
    begin
        Check('C6NoSetSetView', '|f0 |f1 Tag: 2..5|n 4:2345|f0 |f1 Tag: 2..5|n 4:2345|3 4:2345|s 2345|w 123456');
    end;

    [Test]
    procedure Record_SetViewEmptyInGroup1_NoSetYet_MakesNone_LookupRun()
    begin
        Check('C6NoSetSetViewEmpty', '|f0 |f1 |n 6:123456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_SetRecFilterInGroup1_NoSetYet_CreatesSet_LookupRun()
    begin
        Check('C6NoSetSetRecFilter', '|f0 |f1 Id: 2|n 1:2|f0 |f1 Id: 2|n 1:2|3 1:2|s 2|w 123456');
    end;

    [Test]
    procedure RecordRef_SetViewInGroup1_NoSetYet_CreatesSet_LookupRun()
    begin
        Check('C6NoSetRefSetView', '|f0 |f1 Tag: 2..5|n 4:2345|f0 |f1 Tag: 2..5|n 4:2345|3 4:2345|s 2345|w 123456');
    end;

    [Test]
    procedure Record_SetViewInGroup1_NoSetYet_ThenTakenBack_LookupRun()
    begin
        Check('C6NoSetViewThenTakeBack', '|f0 |f1 |n 6:123456|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_Copy_FromSettingVariable_UnderLookupSet()
    begin
        Check('C7CopyHolder', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_CopyFilters_FromSettingVariable_UnderLookupSet()
    begin
        Check('C7CopyFiltersHolder', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_Copy_FromSettingVariable_ThenLookupSetTakenBack_TargetKeepsNone()
    begin
        Check('C7CopyHolderTakeBack', '|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_CopyFilters_FromSettingVariable_ThenLookupSetTakenBack_TargetKeepsNone()
    begin
        Check('C7CopyFiltersHolderTakeBack', '|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_Copy_FromSecondVariableWithGroup1Filter_UnderLookupSet()
    begin
        Check('C7CopySecond', '|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|w 123456');
    end;

    [Test]
    procedure Record_CopyFilters_FromSecondVariableWithGroup1Filter_UnderLookupSet()
    begin
        Check('C7CopyFiltersSecond', '|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|w 123456');
    end;

    [Test]
    procedure Record_Copy_FromTemporaryWithGroup1Filter_WritesLookupSet()
    begin
        Check('C7CopyTempSource', '|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|w 123456');
    end;

    [Test]
    procedure Record_CopyFilters_FromTemporaryWithGroup1Filter_WritesLookupSet()
    begin
        Check('C7CopyFiltersTempSource', '|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|w 123456');
    end;

    [Test]
    procedure TempRecord_Copy_FromTemporaryWithGroup1Filter_UnderLookupSet()
    begin
        Check('C7CopyTempTemp', '|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|w 123456');
    end;

    [Test]
    procedure TempRecord_CopyFilters_FromTemporaryWithGroup1Filter_UnderLookupSet()
    begin
        Check('C7CopyFiltersTempTemp', '|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|w 123456');
    end;

    [Test]
    procedure TempRecord_Group1Filter_NoSetYet_WritesDatabaseSet_LookupRun()
    begin
        Check('C7NoSetTempSource', '|f0 |f1 Tag: 2..4|n 3:234|f0 |f1 Tag: 2..4|n 3:234|3 3:234|s 234|w 123456');
    end;

    [Test]
    procedure Record_ByValue_Callee_SeesLookupSet()
    begin
        Check('C8Callee', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|after|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|caller|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_ByValue_CalleeGroup0Filter_StaysLocal_UnderLookupSet()
    begin
        Check('C8CalleeGroup0', '|f0 Tag: 2..4|f1 Lookup Kind: <>B&<>C|n 2:24|after|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|caller|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_ByValue_CalleeGroup1SetRange_ChangesLookupSetForAll()
    begin
        Check('C8CalleeGroup1Add', '|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|after|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|caller|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|w 123456');
    end;

    [Test]
    procedure Record_ByValue_CalleeTakesBackLookupSet_ForAll()
    begin
        Check('C8CalleeTakeBack', '|f0 |f1 |n 6:123456|3 6:123456|s 123456|after|f0 |f1 |n 6:123456|caller|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure Record_ByValue_CalleeReset_KeepsLookupSet()
    begin
        Check('C8CalleeReset', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|after|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|caller|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_ByValue_SettingVariableTakesBackLookupSet_CalleeSeesAll()
    begin
        Check('C8CalleeHolderTakesBack', '|f0 |f1 |n 6:123456|after|f0 |f1 |n 6:123456|caller|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_GetTable_UnderLookupSet()
    begin
        Check('C8GetTable', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|after|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|caller|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_SetTable_UnderLookupSet()
    begin
        Check('C8SetTable', '|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|after|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|caller|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_GetTableThenLookupSetTakenBack_Gone()
    begin
        Check('C8GetTableTakeBack', '|f0 |f1 |n 6:123456|after|f0 |f1 |n 6:123456|caller|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_SetTableThenLookupSetTakenBack_CopyKeepsNone()
    begin
        Check('C8SetTableTakeBack', '|f0 |f1 |n 6:123456|after|f0 |f1 |n 6:123456|caller|f0 |f1 |n 6:123456|3 6:123456|s 123456|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_Group1SetRange_ChangesLookupSetForAll()
    begin
        Check('C8RefGroup1Add', '|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|after|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|caller|f0 |f1 Tag: 2..4, Lookup Kind: <>B&<>C|n 2:24|3 2:24|s 24|w 123456');
    end;

    [Test]
    procedure RecordRef_ByValue_SetTableIntoCopy_UnderLookupSet()
    begin
        Check('C8SetTableIntoCopy', '|r Yes|val 2,2,B,2|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|after|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|caller|f0 |f1 Lookup Kind: <>B&<>C|n 3:245|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure RecordRef_RecordId_AfterFindFirst_UnderLookupSet_FirstSetRow()
    begin
        Check('C9RefRecordId', '|r Yes|r G1T Row: 2|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure TempRecordRef_RecordId_AfterFindFirst_UnderLookupSet()
    begin
        Check('C9TempRefRecordId', '|r Yes|r G1T Row: 6|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_LoadFields_RowOutsideLookupSet_ReturnsTrue()
    begin
        Check('C9LoadFields', '|r Yes|r Yes|r Yes|val 6,6,C,6|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_SetLoadFields_GetOutsideLookupSet_Succeeds()
    begin
        Check('C9SetLoadFields', '|r Yes|r Yes|val 6,6,C,6|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_SetLoadFields_AfterGet_UnderLookupSet()
    begin
        Check('C9SetLoadFieldsAfterGet', '|r Yes|r Yes|r Yes|val 6,6,C,6|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure Record_JitLoad_RowOutsideLookupSet_Loads()
    begin
        Check('C9JitLoad', '|r Yes|r 6|r Yes|val 6,6,C,6|3 3:245|s 245|w 123456');
    end;

    [Test]
    procedure RecordRef_SetLoadFieldsGetLoadFields_RowOutsideLookupSet_ReturnsTrue()
    begin
        Check('C9RefLoadFields', '|r Yes|r Yes|r 6|3 3:245|s 245|w 123456');
    end;
}
