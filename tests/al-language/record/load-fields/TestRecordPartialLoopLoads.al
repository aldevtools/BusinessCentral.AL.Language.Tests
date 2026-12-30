// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-partial-records
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/sessioninformation/sessioninformation-sqlstatementsexecuted-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); own objects 94854..94857
// local object: the tests commit, and the subscriber and the fields of the table are part of the claims.
// Area: how many SQL statements a record read with SetLoadFields costs when a field that was not loaded is needed.
//   Loop cells: FindSet and Next over 1, 2 and 20 rows with SetLoadFields(Name); in every row Note is needed by a direct read, a var
//   parameter, a by-value parameter (another codeunit, a local procedure), or a copy (:=, TransferFields, Copy) to a temporary record or
//   to a second variable. Value: the statements of that step as "first row/all later rows", then those of Next as
//   "first Next/all later Nexts". The Next after the load reads the rows again, once. With 300 rows one later Next sent one more (BC
//   27.2, 28.5 and 29.1, the same for a direct read, a var and a by-value parameter); that depends on how BC fetches rows and is not
//   asserted.
//   Write cells: Get with SetLoadFields(Name), then Modify, Insert under a new key, Delete or Rename. Value: the statements more than the
//   same write of a fully loaded record. Only the difference is asserted, because the cost of the write itself depends on the session.
// Neighbors: LTP81LoadFields.Codeunit.al RN_JitRead_UnloadedField_LoadsWhich (which fields are loaded after a direct read and in the next
//   row), BVLCallee.Codeunit.al (which fields a by-value copy has loaded). Neither counts statements.
// Not measured: a copy to another table, RecordRef, a FlowField, a Blob, a Commit or a write inside the loop.
// BC versions: 27, 28, 29

table 94854 "REC LoopLoad Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[50]) { }
        field(3; Note; Text[50]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 94855 "REC LoopLoad Callee"
{
    procedure NoteByValue(LoopRow: Record "REC LoopLoad Row"): Text
    begin
        exit(LoopRow.Note);
    end;

    procedure NoteByVar(var LoopRow: Record "REC LoopLoad Row"): Text
    begin
        exit(LoopRow.Note);
    end;

    procedure NameByValue(LoopRow: Record "REC LoopLoad Row"): Text
    begin
        exit(LoopRow.Name);
    end;
}

codeunit 94856 "REC LoopLoad Subscriber"
{
    EventSubscriberInstance = Manual;

    var
        ReadIn: Text;
        TextRead: Text;

    procedure SetReadIn(NewReadIn: Text)
    begin
        ReadIn := NewReadIn;
        TextRead := '';
    end;

    procedure GetTextRead(): Text
    begin
        exit(TextRead);
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC LoopLoad Row", OnBeforeModifyEvent, '', false, false)]
    local procedure BeforeModify(var Rec: Record "REC LoopLoad Row")
    begin
        if ReadIn = 'before' then
            TextRead := Rec.Note;
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC LoopLoad Row", OnAfterModifyEvent, '', false, false)]
    local procedure AfterModify(var Rec: Record "REC LoopLoad Row")
    begin
        case ReadIn of
            'after':
                TextRead := Rec.Note;
            'loaded':
                TextRead := Rec.Name;
        end;
    end;
}

codeunit 94857 "REC LoopLoad Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Callee: Codeunit "REC LoopLoad Callee";
        Observer: Codeunit "Probe Observer";

    // CLAIM: reading a field that was not loaded costs one statement in the first row and one in the Next after it. Later rows cost none (loops of up to 20 rows).
    [Test]
    procedure Record_SetLoadFields_DirectReadInLoop_LoadsOnce()
    begin
        Initialize();
        ObserveLoop('direct');
        ExpectLoop('direct', '1/0 next 1/0');
        Observer.Verify();
    end;

    // CLAIM: the same read through a var parameter costs the same.
    [Test]
    procedure Record_SetLoadFields_VarParameterInLoop_LoadsOnce()
    begin
        Initialize();
        ObserveLoop('var');
        ExpectLoop('var', '1/0 next 1/0');
        Observer.Verify();
    end;

    // CLAIM: the same read through a by-value parameter costs the same too: later rows cost no statement, in the procedure or in Next (up to 20 rows). The
    // documentation says that a load in a by-value copy does not update the enumerator, "which means future iterations will also require
    // JIT load".
    [Test]
    procedure Record_SetLoadFields_ByValueParameterInLoop_LoadsOnce()
    begin
        Initialize();
        ObserveLoop('value');
        ObserveLoop('value local');
        ExpectLoop('value', '1/0 next 1/0');
        ExpectLoop('value local', '1/0 next 1/0');
        Observer.Verify();
    end;

    // CLAIM: reading only a loaded field costs no statement, directly or through a by-value parameter.
    [Test]
    procedure Record_SetLoadFields_ReadLoadedFieldInLoop_LoadsNothing()
    begin
        Initialize();
        ObserveLoop('loaded field');
        ObserveLoop('value loaded field');
        ExpectLoop('loaded field', '0/0 next 0/0');
        ExpectLoop('value loaded field', '0/0 next 0/0');
        Observer.Verify();
    end;

    // CLAIM: copying to a temporary record costs what a read of the missing field costs, with :=, TransferFields and Copy.
    [Test]
    procedure Record_SetLoadFields_CopyToTemporaryInLoop_LoadsOnce()
    begin
        Initialize();
        ObserveLoop('temp assign');
        ObserveLoop('temp transfer');
        ObserveLoop('temp copy');
        ExpectLoop('temp assign', '1/0 next 1/0');
        ExpectLoop('temp transfer', '1/0 next 1/0');
        ExpectLoop('temp copy', '1/0 next 1/0');
        Observer.Verify();
    end;

    // CLAIM: to a second record variable that is not temporary, := and Copy cost no statement; TransferFields costs what a read costs.
    [Test]
    procedure Record_SetLoadFields_CopyToSecondVariableInLoop_OnlyTransferFieldsLoads()
    begin
        Initialize();
        ObserveLoop('second assign');
        ObserveLoop('second transfer');
        ObserveLoop('second copy');
        ExpectLoop('second assign', '0/0 next 0/0');
        ExpectLoop('second transfer', '1/0 next 1/0');
        ExpectLoop('second copy', '0/0 next 0/0');
        Observer.Verify();
    end;

    // CLAIM: a record read without SetLoadFields costs no statement in any of these steps (the control of the cells above).
    [Test]
    procedure Record_NoSetLoadFields_SameStepsInLoop_LoadNothing()
    var
        Step: Text;
    begin
        Initialize();
        foreach Step in LoopSteps() do begin
            Observer.Observe(Step, Loop(Step, false, 20));
            Observer.Expect(Step, '0/0 next 0/0');
        end;
        Observer.Verify();
    end;

    // CLAIM: Modify of a partial record costs no extra statement, also with a subscriber that reads nothing or only a loaded field. It costs
    // one when a subscriber reads a field that was not loaded.
    [Test]
    procedure Record_Modify_PartialRecord_LoadsOnlyWhatASubscriberReads()
    var
        Subscriber: Codeunit "REC LoopLoad Subscriber";
    begin
        Initialize();
        Observer.Observe('not bound', ExtraStatements('modify'));
        BindSubscription(Subscriber);
        Observer.Observe('reads nothing', ExtraStatements('modify'));
        Subscriber.SetReadIn('loaded');
        Observer.Observe('reads a loaded field', ExtraStatements('modify') + ' ' + Subscriber.GetTextRead());
        Subscriber.SetReadIn('before');
        Observer.Observe('reads Note before', ExtraStatements('modify') + ' ' + Subscriber.GetTextRead());
        Subscriber.SetReadIn('after');
        Observer.Observe('reads Note after', ExtraStatements('modify') + ' ' + Subscriber.GetTextRead());
        UnbindSubscription(Subscriber);
        Observer.Expect('not bound', '0');
        Observer.Expect('reads nothing', '0');
        Observer.Expect('reads a loaded field', '0 changed');
        Observer.Expect('reads Note before', '1 note 1');
        Observer.Expect('reads Note after', '1 note 1');
        Observer.Verify();
    end;

    // CLAIM: Insert under a new key, Delete and Rename of a partial record cost one extra statement each: they need every field.
    [Test]
    procedure Record_InsertDeleteRename_PartialRecord_LoadTheRow()
    begin
        Initialize();
        Observer.Observe('insert', ExtraStatements('insert'));
        Observer.Observe('delete', ExtraStatements('delete'));
        Observer.Observe('rename', ExtraStatements('rename'));
        Observer.Expect('insert', '1');
        Observer.Expect('delete', '1');
        Observer.Expect('rename', '1');
        Observer.Verify();
    end;

    // Runs every step once without counting it: the first call ever of a codeunit on a server costs one statement of its own.
    local procedure Initialize()
    var
        LoopRow: Record "REC LoopLoad Row";
        Step: Text;
    begin
        foreach Step in LoopSteps() do
            Loop(Step, true, 1);
        LoopRow.DeleteAll();
        Commit();
    end;

    local procedure LoopSteps(): List of [Text]
    var
        Steps: Text;
    begin
        Steps := 'loaded field,direct,var,value,value local,value loaded field,temp assign,temp transfer,temp copy,second assign,second transfer,second copy';
        exit(Steps.Split(','));
    end;

    local procedure ObserveLoop(Step: Text)
    begin
        Observer.Observe(Step + ' 1 row', Loop(Step, true, 1));
        Observer.Observe(Step + ' 2 rows', Loop(Step, true, 2));
        Observer.Observe(Step + ' 20 rows', Loop(Step, true, 20));
    end;

    local procedure ExpectLoop(Step: Text; Value: Text)
    begin
        Observer.Expect(Step + ' 1 row', Value);
        Observer.Expect(Step + ' 2 rows', Value);
        Observer.Expect(Step + ' 20 rows', Value);
    end;

    // Seeds and commits the rows, then runs the loop. Raises when a step does not give the stored value of the field in any row.
    local procedure Loop(Step: Text; Partial: Boolean; RowCount: Integer): Text
    var
        LoopRow: Record "REC LoopLoad Row";
        SecondLoopRow: Record "REC LoopLoad Row";
        TempLoopRow: Record "REC LoopLoad Row" temporary;
        Before: BigInteger;
        FirstNext: BigInteger;
        InFirstRow: BigInteger;
        InLaterRows: BigInteger;
        LaterNexts: BigInteger;
        Expected: Text;
        Got: Text;
        RowNo: Integer;
        StepsMoved: Integer;
    begin
        Seed(RowCount);
        SelectLatestVersion();
        if Partial then
            LoopRow.SetLoadFields(Name);
        LoopRow.FindSet();
        repeat
            RowNo += 1;
            Before := SessionInformation.SqlStatementsExecuted();
            case Step of
                'loaded field':
                    Got := LoopRow.Name;
                'direct':
                    Got := LoopRow.Note;
                'var':
                    Got := Callee.NoteByVar(LoopRow);
                'value':
                    Got := Callee.NoteByValue(LoopRow);
                'value local':
                    Got := LocalNoteByValue(LoopRow);
                'value loaded field':
                    Got := Callee.NameByValue(LoopRow);
                'temp assign':
                    TempLoopRow := LoopRow;
                'temp transfer':
                    TempLoopRow.TransferFields(LoopRow);
                'temp copy':
                    TempLoopRow.Copy(LoopRow);
                'second assign':
                    SecondLoopRow := LoopRow;
                'second transfer':
                    SecondLoopRow.TransferFields(LoopRow);
                'second copy':
                    SecondLoopRow.Copy(LoopRow);
            end;
            if RowNo = 1 then
                InFirstRow := SessionInformation.SqlStatementsExecuted() - Before
            else
                InLaterRows += SessionInformation.SqlStatementsExecuted() - Before;

            Expected := 'note ' + Format(RowNo);
            if Step.EndsWith('loaded field') then
                Expected := 'name ' + Format(RowNo);
            if Step.StartsWith('temp') then
                Got := TempLoopRow.Note;
            // Reading Note here would load it, so only the key is compared.
            if Step.StartsWith('second') then
                if SecondLoopRow.Id = RowNo then
                    Got := Expected;
            if Got <> Expected then
                Error('%1, row %2: read [%3] and not [%4]', Step, RowNo, Got, Expected);
            Before := SessionInformation.SqlStatementsExecuted();
            StepsMoved := LoopRow.Next();
            if RowNo = 1 then
                FirstNext := SessionInformation.SqlStatementsExecuted() - Before
            else
                LaterNexts += SessionInformation.SqlStatementsExecuted() - Before;
        until StepsMoved = 0;
        if RowNo <> RowCount then
            Error('%1: the loop read %2 rows and not %3', Step, RowNo, RowCount);
        exit(Format(InFirstRow) + '/' + Format(InLaterRows) + ' next ' + Format(FirstNext) + '/' + Format(LaterNexts));
    end;

    local procedure LocalNoteByValue(LoopRow: Record "REC LoopLoad Row"): Text
    begin
        exit(LoopRow.Note);
    end;

    // The statements a write of a partial record costs more than the same write of a full one. Both run once before they are counted, so
    // that what the session reads on the first write of a table is not in the difference. The partial record is written last, so that
    // the text a subscriber keeps is the one it read from the partial record.
    local procedure ExtraStatements(Write: Text): Text
    var
        FullRecord: BigInteger;
        PartialRecord: BigInteger;
    begin
        WriteStatements(Write, true);
        WriteStatements(Write, false);
        FullRecord := WriteStatements(Write, false);
        PartialRecord := WriteStatements(Write, true);
        exit(Format(PartialRecord - FullRecord));
    end;

    local procedure WriteStatements(Write: Text; Partial: Boolean): BigInteger
    var
        LoopRow: Record "REC LoopLoad Row";
        Before: BigInteger;
    begin
        Seed(1);
        SelectLatestVersion();
        if Partial then
            LoopRow.SetLoadFields(Name);
        LoopRow.Get(1);
        Before := SessionInformation.SqlStatementsExecuted();
        case Write of
            'modify':
                begin
                    LoopRow.Name := 'changed';
                    LoopRow.Modify();
                end;
            'insert':
                begin
                    LoopRow.Id := 2;
                    LoopRow.Insert();
                end;
            'delete':
                LoopRow.Delete();
            'rename':
                LoopRow.Rename(3);
        end;
        Commit();
        exit(SessionInformation.SqlStatementsExecuted() - Before);
    end;

    local procedure Seed(RowCount: Integer)
    var
        LoopRow: Record "REC LoopLoad Row";
        i: Integer;
    begin
        LoopRow.DeleteAll();
        for i := 1 to RowCount do begin
            LoopRow.Id := i;
            LoopRow.Name := 'name ' + Format(i);
            LoopRow.Note := 'note ' + Format(i);
            LoopRow.Insert();
        end;
        Commit();
    end;
}
