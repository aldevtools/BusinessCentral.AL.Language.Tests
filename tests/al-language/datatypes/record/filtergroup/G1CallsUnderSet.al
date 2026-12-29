// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects in G1CallsObjects.al (enum 96750, tables 96750 to 96752, codeunits 96753 and 96754)
// local object: a filter in group 1 stays on the table for the session, so no shared fixture table is used
// Area: one Record variable sets a filter in filter group 1; then another Record or RecordRef variable of the table, database or
//   temporary, makes one call. Four kinds of set: StoredSet (stored Enum field), FlowFilterSet (a FlowFilter alone), LookupSet (lookup
//   FlowField), ExistSet (exist FlowField and its FlowFilter). Rows 1 to 6; the sets leave 135, 123456, 245 and 245.
//   Groups: calls that leave the view alone, calls on the reader's own view, calls on the setting variable, reads, writes, hand-over
//   to another variable, a temporary reader, and a reader that is itself in filter group 1.
//   One test is one group under one kind; the failure message names each call that differs.
// Expected text per call, ' / ' separated: what the call returned; the reader's filters in its current group; its group 1 filters;
//   its Count and rows; Count and rows of a third variable; every stored row after the set is taken back (Id, with (Tag;Amount) where
//   they differ from Id).
// Already pinned elsewhere, not repeated: RECFG1OtherVariable.Codeunit.al (codeunit 97452): with a stored set Count, IsEmpty, Get,
//   Reset, Clear, DeleteAll, Insert, Modify, ModifyAll; with a FlowField or FlowFilter set Init, SetRange, Clear, Get, FindFirst,
//   FindLast, IsEmpty, Modify, Delete, CalcFields.
// Not measured: page, report and XmlPort readers; another company; a SumIndexField set; several field types in one set; a source
//   variable with its own group 1 filters in Copy or CopyFilters; Truncate, Consistent, DeleteLink, CopyLinks; a temporary RecordRef
//   beyond no call.
// BC versions: measured on 28.5

codeunit 96754 "REC G1C Calls Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Calls: Codeunit "REC G1C Calls";
        Observer: Codeunit "Probe Observer";
        Kind: Text;
        Temp: Boolean;

    local procedure Start(NewKind: Text)
    begin
        Kind := NewKind;
        Temp := false;
        Clear(Observer);
        Calls.TakeBack();
    end;

    local procedure Stop()
    begin
        Calls.TakeBack();
        Observer.Verify();
    end;

    local procedure Pick(S: Text; F: Text; L: Text; X: Text): Text
    begin
        case Kind of
            'S':
                exit(S);
            'F':
                exit(F);
            'L':
                exit(L);
            'X':
                exit(X);
        end;
    end;

    local procedure SetText(): Text
    begin
        exit(Pick('Kind: <>B&<>C', 'User Filter: ME', 'Lookup Kind: <>B&<>C', 'User Filter: ME, Denied: No'));
    end;

    local procedure Base(): Text
    begin
        exit(Pick('3:135', '6:123456', '3:245', '3:245'));
    end;

    local procedure ViewWhere(): Text
    begin
        exit(Pick('WHERE(Field3=1(<>2&<>3))', 'WHERE(Field10=1(ME))', 'WHERE(Field11=1(<>2&<>3))', 'WHERE(Field10=1(ME),Field12=1(0))'));
    end;

    local procedure See(Call: Text; Returned: Text; Own: Text; Group1: Text; Rows: Text; Third: Text; Stored: Text)
    begin
        Observer.Observe(Call, Calls.Run(Call, Kind, Temp));
        Observer.Expect(Call, StrSubstNo('%1 / %2 / %3 / %4 / %5 / %6', Returned, Own, Group1, Rows, Third, Stored));
    end;

    // The set stays as it was and the reader has no filter of its own.
    local procedure Same(Call: Text; Returned: Text)
    begin
        See(Call, Returned, '', SetText(), Base(), Base(), '123456');
    end;

    // The reader's own view changes; the set and the stored rows do not.
    local procedure OwnView(Call: Text; Returned: Text; Own: Text; Rows: Text)
    begin
        See(Call, Returned, Own, SetText(), Rows, Base(), '123456');
    end;

    // The call writes: the reader and a third variable see the same rows afterwards.
    local procedure Written(Call: Text; Returned: Text; Rows: Text; Stored: Text)
    begin
        See(Call, Returned, '', SetText(), Rows, Rows, Stored);
    end;

    // The call changes the set: the third variable sees the new rows.
    local procedure Changed(Call: Text; Own: Text; Group1: Text; Rows: Text)
    begin
        See(Call, '', Own, Group1, Rows, Rows, '123456');
    end;

    local procedure Fails(Call: Text; Message: Text)
    begin
        asserterror Calls.Run(Call, Kind, Temp);
        Observer.Observe(Call, GetLastErrorText());
        Observer.Expect(Call, Message);
    end;

    local procedure ViewUntouched(NewKind: Text)
    begin
        Start(NewKind);
        Same('None', '');
        Same('Views', 'VERSION(1) SORTING(Field1) ' + ViewWhere() + ',VERSION(1) SORTING(Field1)');
        if Kind = 'S' then begin
            Same('Init', '');
            Same('CalcFields', 'C,Yes');
        end;
        Same('Validate', '');
        Same('ValidateNoValue', '');
        Same('TestFieldPasses', '');
        Fails('TestFieldFails', 'Tag must have a value in G1C Row: Id=0. It cannot be zero or empty.');
        Fails('FieldError', 'Tag x in G1C Row Id=''0''.');
        Fails('Relation', 'No relationship has been associated with the field Tag in G1C Row.');
        Same('Names', 'Tag,2,Tag,G1C Row,G1C Row,Yes');
        Same('Flags', 'No,Yes,Yes,Yes,Id');
        Same('RecordId', 'G1C Row: 0');
        Same('Position', 'Field1=0(0)');
        Same('SecurityFiltering', 'Validated');
        Same('LockTable', '');
        Same('ReadIsolation', '');
        Same('ReadIsolationGet', 'Default');
        Same('AreFieldsLoaded', 'No');
        Same('Links', 'Yes');
        Same('CountApprox', Pick('3', '6', '3', '3'));
        Same('ReadConsistency', 'No');
        Same('TransferFields', '');
        Same('ChangeCompany', 'Yes');
        Same('ByValue', '');
        Same('ByVar', '');
        Same('Assign', '');
        Same('Variant', '');
        Same('RRNone', '');
        Same('RRNames', '96752,G1C Row,G1C Row,Yes,3,Yes');
        Same('RRKeyAndField', '1,2,1');
        Same('RRInit', 'G1C Row: 0');
        Same('RRFieldValidate', '');
        Fails('RRFieldTestFails', 'Tag must have a value in G1C Row: Id=0. It cannot be zero or empty.');
        Same('RRReset', '');
        Same('RRCloseOpen', '');
        Same('RRQueries', Pick('No,No,No,3', 'No,No,No,6', 'No,No,No,3', 'No,No,No,3'));
        Same('RRReadIsolation', '');
        Same('RRSetLoadFields', 'Yes');
        Stop();
    end;

    local procedure OwnViewCalls(NewKind: Text)
    var
        Ranged: Text;
        Sorted: Text;
        SortedRows: Text;
    begin
        Start(NewKind);
        Ranged := Pick('2:35', '4:2345', '3:245', '3:245');
        SortedRows := Pick('3:531', '6:654321', '3:542', '3:542');
        if Kind = 'S' then
            OwnView('SetRange', '', 'Id: 2..5', Ranged)
        else
            Same('Reset', '');
        OwnView('SetFilter', '', 'Id: 1|3|6', Pick('2:13', '3:136', '0:', '0:'));
        Same('SetRangeBack', '');
        OwnView('CopyFilters', '', 'Id: 2..4', Pick('1:3', '3:234', '2:24', '2:24'));
        OwnView('CopyFilter', 'Id: 2..4, Tag: 2..5', 'Id: 2..5', Ranged);
        OwnView('SetView', '', 'Id: 2..5', Ranged);
        OwnView('SetRecFilter', '', 'Id: 2', Pick('0:', '1:2', '1:2', '1:2'));
        Sorted := 'VERSION(1) SORTING(Field2) ORDER(1)';
        OwnView('SetCurrentKey', 'Yes,' + Sorted + ' ' + ViewWhere() + ',' + Sorted, '', SortedRows);
        Sorted := 'VERSION(1) SORTING(Field1) ORDER(1)';
        SortedRows := Pick('3:531', '6:654321', '3:542', '3:542');
        OwnView('Ascending', 'No,No,' + Sorted + ' ' + ViewWhere() + ',' + Sorted, '', SortedRows);
        See('Marks', 'Yes', 'Marked: Yes', 'Marked: Yes, ' + SetText(), Pick('1:1', '2:12', '1:2', '1:2'), Base(), '123456');
        Same('ClearMarks', '');
        OwnView('FilterGroup2', '', '', Ranged);
        OwnView('FilterGroupCrossColumn', '', '', Pick('1:5', '2:25', '2:25', '2:25'));
        Same('SetLoadFields', 'Yes');
        Same('SetBaseLoadFields', '');
        Same('SetAutoCalcFields', Pick('Yes,B', 'Yes,B', 'Yes,A', 'Yes,A'));
        OwnView('GetFilter', '2..5,,2,5,Yes', 'Id: 2..5', Ranged);
        Changed('SetupOwnSet', '', 'Id: 1..4, ' + SetText(), Pick('2:13', '4:1234', '2:24', '2:24'));
        OwnView('RRSetView', '', 'Id: 2..5', Ranged);
        OwnView('RRSetRecFilter', '', 'Id: 2', Pick('0:', '1:2', '1:2', '1:2'));
        OwnView('RRFieldSetRange', '', 'Id: 2..5', Ranged);
        OwnView('RRFieldSetFilter', '1|3|6', 'Id: 1|3|6', Pick('2:13', '3:136', '0:', '0:'));
        Same('RRCurrentKeyIndex', 'Tag,VERSION(1) SORTING(Field2)');
        Stop();
    end;

    local procedure SetterCalls(NewKind: Text)
    begin
        Start(NewKind);
        Same('SetterClear', '');
        Same('SetterReset', '');
        Same('SetterClearThenCount', Pick('3', '6', '3', '3'));
        Same('SetterOutOfScope', '');
        Stop();
    end;

    local procedure Reads(NewKind: Text)
    begin
        Start(NewKind);
        Same('GetBySystemId', 'Yes,2');
        if Kind = 'S' then
            Same('FindLast', 'Yes,5');
        Same('FindSetForUpdate', Pick('Yes,1', 'Yes,1', 'Yes,2', 'Yes,2'));
        Same('Find', Pick('Yes,1,Yes,5,No,Yes,3', 'Yes,1,Yes,6,Yes,Yes,3', 'Yes,2,Yes,5,Yes,Yes,4', 'Yes,2,Yes,5,Yes,Yes,4'));
        Same('NextWithoutFind', Pick('1,1', '1,1', '1,2', '1,2'));
        Same('NextSteps', Pick('2,5,-1,3', '2,3,-1,2', '2,5,-1,4', '2,5,-1,4'));
        Same('CalcSums', Pick('9', '21', '11', '11'));
        Same('LoadFields', 'Yes');
        Same('RRFindLast', Pick('Yes,5', 'Yes,6', 'Yes,5', 'Yes,5'));
        Same('RRGet', 'Yes');
        Same('RRGetBySystemId', 'Yes');
        Stop();
    end;

    local procedure Writes(NewKind: Text)
    var
        Inserted: Text;
        Deleted: Text;
    begin
        Start(NewKind);
        Inserted := Pick('3:135', '7:1234569', '4:2459', '4:2459');
        Deleted := Pick('3:135', '5:13456', '2:45', '2:45');
        Same('InsertExisting', 'No');
        if Kind = 'S' then
            Written('DeleteOutsideSet', 'Yes', Deleted, '13456')
        else begin
            Written('Insert', 'Yes', Inserted, '1234569');
            Written('ModifyAll', '', Base(), Pick('', '1(9;1)2(9;2)3(9;3)4(9;4)5(9;5)6(9;6)', '12(9;2)34(9;4)5(9;5)6', '12(9;2)34(9;4)5(9;5)6'));
            Written('DeleteAll', '', '0:', Pick('', '', '136', '136'));
        end;
        Written('RenameOutsideSet', 'Yes', Pick('4:13512', '6:1345612', '3:4512', '3:4512'), '1345612(2;2)');
        Written('RRInsert', 'Yes', Inserted, '1234569(0;0)');
        Written('RRModify', 'Yes', Pick('4:1235', '6:123456', '3:245', '3:245'), '12(8;0)3456');
        Written('RRDelete', 'Yes', Deleted, '13456');
        Written('RRDeleteAll', '', '0:', Pick('246', '', '136', '136'));
        Stop();
    end;

    local procedure HandOver(NewKind: Text)
    var
        Ranged: Text;
    begin
        Start(NewKind);
        Ranged := Pick('2:35', '4:2345', '3:245', '3:245');
        Same('CopyTo', '');
        OwnView('CopyFrom', '', 'Id: 2..5', Ranged);
        OwnView('CopyShareFalse', '', 'Id: 2..4', Pick('1:3', '3:234', '2:24', '2:24'));
        Same('ByValueSetTable', Pick('1', '1', '2', '2'));
        Same('SetTable', Pick('Yes,1', 'Yes,1', 'Yes,2', 'Yes,2'));
        Same('GetTable', '');
        OwnView('RRGetTable', '', 'Id: 2..5', Ranged);
        Same('RRSetTable', '');
        Same('RRDuplicate', '');
        Same('RRAssign', '');
        Stop();
    end;

    local procedure TemporaryReader(NewKind: Text)
    var
        Sorted: Text;
    begin
        Start(NewKind);
        Temp := true;
        Same('None', '');
        Same('Init', '');
        Same('Validate', '');
        Same('Names', 'Tag,2,Tag,G1C Row,G1C Row,Yes');
        Same('ReadIsolation', '');
        OwnView('SetRange', '', 'Id: 2..5', Pick('2:35', '4:2345', '3:245', '3:245'));
        OwnView('SetFilter', '', 'Id: 1|3|6', Pick('2:13', '3:136', '0:', '0:'));
        Same('Clear', '');
        Same('Reset', '');
        Sorted := 'VERSION(1) SORTING(Field2) ORDER(1)';
        OwnView('SetCurrentKey', 'Yes,' + Sorted + ' ' + ViewWhere() + ',' + Sorted, '', Pick('3:531', '6:654321', '3:542', '3:542'));
        Same('GetOutsideSet', 'Yes,2');
        Same('FindLast', Pick('Yes,5', 'Yes,6', 'Yes,5', 'Yes,5'));
        Same('NextSteps', Pick('2,5,-1,3', '2,3,-1,2', '2,5,-1,4', '2,5,-1,4'));
        OwnView('Insert', 'Yes', '', Pick('3:135', '7:1234569', '4:2459', '4:2459'));
        Same('ModifyOutsideSet', 'Yes');
        OwnView('DeleteOutsideSet', 'Yes', '', Pick('3:135', '5:13456', '2:45', '2:45'));
        OwnView('DeleteAll', '', '', '0:');
        Same('ByValue', '');
        Same('Assign', '');
        Same('GetTable', '');
        OwnView('RRNone', '', '', '0:');
        Stop();
    end;

    local procedure ReaderInGroup1(NewKind: Text)
    var
        Ranged: Text;
        TagRange: Text;
    begin
        Start(NewKind);
        Ranged := Pick('2:35', '4:2345', '3:245', '3:245');
        TagRange := 'Tag: 2..5, ' + SetText();
        Same('G1Reset', '');
        Same('G1Clear', '');
        OwnView('G1CopyFilters', '', 'Id: 2..4', Pick('1:3', '3:234', '2:24', '2:24'));
        Same('G1CopyFiltersEmpty', '');
        OwnView('G1Copy', '', 'Id: 2..4', Pick('1:3', '3:234', '2:24', '2:24'));
        OwnView('G1CopyFilter', '', SetText(), Base());
        OwnView('G1SetViewEmpty', '', SetText(), Base());
        OwnView('G1SetRangeNoValue', '', SetText(), Base());
        OwnView('G1Reads', Pick('Yes,Yes,3', 'Yes,Yes,6', 'Yes,Yes,3', 'Yes,Yes,3'), SetText(), Base());
        Changed('G1SetView', TagRange, TagRange, Ranged);
        Changed('G1SetRecFilter', 'Id: 2, ' + SetText(), 'Id: 2, ' + SetText(), Pick('0:', '1:2', '1:2', '1:2'));
        Same('G1RRReset', '');
        Changed('G1RRSetView', TagRange, TagRange, Ranged);
        Changed('G1RRFieldSetRange', TagRange, TagRange, Ranged);
        Stop();
    end;

    [Test]
    procedure ViewUntouched_StoredSet()
    begin
        ViewUntouched('S');
    end;

    [Test]
    procedure ViewUntouched_FlowFilterSet()
    begin
        ViewUntouched('F');
    end;

    [Test]
    procedure ViewUntouched_LookupSet()
    begin
        ViewUntouched('L');
    end;

    [Test]
    procedure ViewUntouched_ExistSet()
    begin
        ViewUntouched('X');
    end;

    [Test]
    procedure OwnView_StoredSet()
    begin
        OwnViewCalls('S');
    end;

    [Test]
    procedure OwnView_FlowFilterSet()
    begin
        OwnViewCalls('F');
    end;

    [Test]
    procedure OwnView_LookupSet()
    begin
        OwnViewCalls('L');
    end;

    [Test]
    procedure OwnView_ExistSet()
    begin
        OwnViewCalls('X');
    end;

    [Test]
    procedure Setter_StoredSet()
    begin
        SetterCalls('S');
    end;

    [Test]
    procedure Setter_FlowFilterSet()
    begin
        SetterCalls('F');
    end;

    [Test]
    procedure Setter_LookupSet()
    begin
        SetterCalls('L');
    end;

    [Test]
    procedure Setter_ExistSet()
    begin
        SetterCalls('X');
    end;

    [Test]
    procedure Reads_StoredSet()
    begin
        Reads('S');
    end;

    [Test]
    procedure Reads_FlowFilterSet()
    begin
        Reads('F');
    end;

    [Test]
    procedure Reads_LookupSet()
    begin
        Reads('L');
    end;

    [Test]
    procedure Reads_ExistSet()
    begin
        Reads('X');
    end;

    [Test]
    procedure Writes_StoredSet()
    begin
        Writes('S');
    end;

    [Test]
    procedure Writes_FlowFilterSet()
    begin
        Writes('F');
    end;

    [Test]
    procedure Writes_LookupSet()
    begin
        Writes('L');
    end;

    [Test]
    procedure Writes_ExistSet()
    begin
        Writes('X');
    end;

    [Test]
    procedure HandOver_StoredSet()
    begin
        HandOver('S');
    end;

    [Test]
    procedure HandOver_FlowFilterSet()
    begin
        HandOver('F');
    end;

    [Test]
    procedure HandOver_LookupSet()
    begin
        HandOver('L');
    end;

    [Test]
    procedure HandOver_ExistSet()
    begin
        HandOver('X');
    end;

    [Test]
    procedure Temporary_StoredSet()
    begin
        TemporaryReader('S');
    end;

    [Test]
    procedure Temporary_FlowFilterSet()
    begin
        TemporaryReader('F');
    end;

    [Test]
    procedure Temporary_LookupSet()
    begin
        TemporaryReader('L');
    end;

    [Test]
    procedure Temporary_ExistSet()
    begin
        TemporaryReader('X');
    end;

    [Test]
    procedure ReaderInGroup1_StoredSet()
    begin
        ReaderInGroup1('S');
    end;

    [Test]
    procedure ReaderInGroup1_FlowFilterSet()
    begin
        ReaderInGroup1('F');
    end;

    [Test]
    procedure ReaderInGroup1_LookupSet()
    begin
        ReaderInGroup1('L');
    end;

    [Test]
    procedure ReaderInGroup1_ExistSet()
    begin
        ReaderInGroup1('X');
    end;
}
