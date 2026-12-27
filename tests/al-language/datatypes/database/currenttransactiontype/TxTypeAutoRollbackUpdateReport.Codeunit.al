// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-transactionmodel-attribute
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-transactiontype-property
// Scope: in-scope
// local object: a TransactionType = Update report run without its request page inside a TransactionModel::AutoRollback test
//   method, after one defined state of the codeunit, is what is under test. The test before decides, so each state has its
//   own codeunit.
// Fixtures used: shared Assert (60021), ALT Base (60007), report 60030 "TxExec Update Marker"
// Probe (al-runner issue 11709). Measured on a local BC 28.5, standalone app, with the report run as a bare statement. The
//   refusal cases here trap that run with asserterror.
// BC versions: 27, 28, 29
codeunit 74600 "TxAR UR01 No Test Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR01_FirstTestExecute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74600001);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 74601 "TxAR UR01P No Test Perms"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR01P_FirstTestDefaultPermissions_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74601001);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 74602 "TxAR UR02 Empty Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR02_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR02_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74602001);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 74603 "TxAR UR03 Empty Before Run"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR03_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR03_Run_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74603001);
        asserterror UpdateMarker.Run();
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 74604 "TxAR UR04 DeleteAll Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR04_Step1_DeleteAll()
    var
        ALTBase: Record "ALT Base";
    begin
        ALTBase.DeleteAll();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR04_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74604001);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 74605 "TxAR UR05 Error Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR05_Step1_TrappedErrorNoWrite()
    begin
        asserterror Error('x');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR05_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74605001);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 74606 "TxAR UR08 Execute Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR08_Step1_Execute()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74606001);
        UpdateMarker.Execute('');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR08_Execute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74606002);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74606002), 'The report must have run.');
    end;
}

codeunit 74607 "TxAR UR31 Exec Then Error"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR31_Step1_ExecuteInsertTrappedError()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74607001);
        UpdateMarker.Execute('');
        ALTBase."Entry No." := 74607002;
        ALTBase.Insert();
        asserterror Error('x');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR31_Execute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74607003);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74607003), 'The report must have run.');
    end;
}

codeunit 74608 "TxAR UR32 Print Refused Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR32_Step1_InsertTrappedPrint()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        ALTBase."Entry No." := 74608001;
        ALTBase.Insert();
        asserterror UpdateMarker.Print('');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR32_Execute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74608002);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74608002), 'The report must have run.');
    end;
}

codeunit 74609 "TxAR UR10 Exec Refused Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR10_Step1_InsertTrappedExecute()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        ALTBase."Entry No." := 74609001;
        ALTBase.Insert();
        UpdateMarker.SetMarker(74609002);
        asserterror UpdateMarker.Execute('');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR10_Execute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74609003);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74609003), 'The report must have run.');
    end;
}

codeunit 74610 "TxAR UR28 Commit Set Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR28_Step1_CommitSetUpdate()
    begin
        Commit();
        CurrentTransactionType(TransactionType::Update);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR28_Execute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74610001);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74610001), 'The report must have run.');
    end;

    [Test]
    procedure UR28_Step3_ResetsTheType()
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
    end;
}

codeunit 74611 "TxAR UR27 Set In Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR27_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR27_SetUpdateThenRun_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        CurrentTransactionType(TransactionType::Update);
        UpdateMarker.SetMarker(74611001);
        UpdateMarker.Run();
        Assert.IsTrue(ALTBase.Get(74611001), 'The report must have run.');
    end;

    [Test]
    procedure UR27_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 74612 "TxAR UR33 Set First Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR33_FirstTestSetUpdateRun_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        CurrentTransactionType(TransactionType::Update);
        UpdateMarker.SetMarker(74612001);
        UpdateMarker.Run();
        Assert.IsTrue(ALTBase.Get(74612001), 'The report must have run.');
    end;

    [Test]
    procedure UR33_Step2_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}
