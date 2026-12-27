// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-transactionmodel-attribute
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-transactiontype-property
// Scope: in-scope
// local object: a TransactionType = Update report run without its request page inside a TransactionModel::AutoRollback test
//   method, after one defined state of the codeunit, is what is under test. The test before decides, so each state has its
//   own codeunit.
// Fixtures used: shared Assert (60021), ALT Base (60007), report 60030 "TxExec Update Marker", report 67746 "W3 Tx Snapshot",
//   report 97182 "TxU Refresh Report"
// Probe (al-runner issue 11709). Measured with a standalone app on local BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29
codeunit 73431 "TxAR UR01 No Test Before"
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

codeunit 73432 "TxAR UR01P No Test Perms"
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

codeunit 73433 "TxAR UR02 Empty Before"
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

codeunit 73434 "TxAR UR03 Empty Before Run"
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

codeunit 73435 "TxAR UR04 DeleteAll Before"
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

codeunit 73436 "TxAR UR05 Error Before"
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

codeunit 73437 "TxAR UR08 Execute Before"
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

    [Test]
    procedure UR08_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73438 "TxAR UR31 Exec Then Error"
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

    [Test]
    procedure UR31_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73439 "TxAR UR32 Print Refused Before"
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

    [Test]
    procedure UR32_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73440 "TxAR UR10 Exec Refused Before"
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

    [Test]
    procedure UR10_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73441 "TxAR UR28 Commit Set Before"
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
    procedure UR28_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73442 "TxAR UR27 Set In Test"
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

codeunit 73443 "TxAR UR06 Commit Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR06_Step1_Commit()
    begin
        Commit();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR06_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74620601);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73444 "TxAR UR07 Set No Commit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        TypeAfterSet: Text;

    [Test]
    procedure UR07_Step1_Nothing()
    begin
    end;

    [Test]
    procedure UR07_Step2_SetUpdateWithoutCommit()
    begin
        CurrentTransactionType(TransactionType::Update);
        TypeAfterSet := Format(CurrentTransactionType());
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR07_Execute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74620701);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74620701), 'The report must have run.');
        Assert.AreEqual('Update', TypeAfterSet, 'The type right after the setter in the test before.');
    end;

    [Test]
    procedure UR07_Step4_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73445 "TxAR UR09 Static Run Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR09_Step1_StaticRun()
    begin
        Report.Run(Report::"TxExec Update Marker");
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR09_Execute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74620901);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74620901), 'The report must have run.');
    end;

    [Test]
    procedure UR09_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73446 "TxAR UR11 Insert Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR11_Step1_Insert()
    var
        ALTBase: Record "ALT Base";
    begin
        ALTBase."Entry No." := 74621101;
        ALTBase.Insert();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR11_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621102);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73447 "TxAR UR12 Modify Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR12_Step1_Insert()
    var
        ALTBase: Record "ALT Base";
    begin
        ALTBase."Entry No." := 74621201;
        ALTBase.Insert();
    end;

    [Test]
    procedure UR12_Step2_Modify()
    var
        ALTBase: Record "ALT Base";
    begin
        ALTBase."Entry No." := 74621201;
        ALTBase.Name := 'modified';
        ALTBase.Modify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR12_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621202);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73448 "TxAR UR13 FindFirst Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR13_Step1_FindFirst()
    var
        ALTBase: Record "ALT Base";
    begin
        if ALTBase.FindFirst() then;
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR13_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621301);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73449 "TxAR UR14 Insert Error Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR14_Step1_InsertTrappedError()
    var
        ALTBase: Record "ALT Base";
    begin
        ALTBase."Entry No." := 74621401;
        ALTBase.Insert();
        asserterror Error('x');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR14_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621402);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73519 "TxAR Row Writer"
{
    trigger OnRun()
    var
        ALTBase: Record "ALT Base";
    begin
        ALTBase."Entry No." := 74621501;
        ALTBase.Insert();
    end;
}

codeunit 73452 "TxAR UR15 Codeunit Run Before"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR15_Step1_CodeunitRun()
    begin
        Codeunit.Run(Codeunit::"TxAR Row Writer");
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR15_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621502);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73453 "TxAR UR16 Commit Then Empty"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR16_Step1_Commit()
    begin
        Commit();
    end;

    [Test]
    procedure UR16_Step2_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR16_Execute_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621601);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73455 "TxAR UR17 Execute Then Empty"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR17_Step1_Execute()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621701);
        UpdateMarker.Execute('');
    end;

    [Test]
    procedure UR17_Step2_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR17_Execute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621702);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74621702), 'The report must have run.');
    end;

    [Test]
    procedure UR17_Step4_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73456 "TxAR UR18 Static Run"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR18_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR18_StaticRun_Refused()
    begin
        asserterror Report.Run(Report::"TxExec Update Marker");
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73458 "TxAR UR19 RunModal"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR19_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR19_RunModal_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74621901);
        asserterror UpdateMarker.RunModal();
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73459 "TxAR UR20 Print"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR20_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR20_Print_Refused()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74622001);
        asserterror UpdateMarker.Print('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73461 "TxAR UR21 Static Execute"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR21_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR21_StaticExecute_Refused()
    begin
        asserterror Report.Execute(Report::"TxExec Update Marker", '');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73462 "TxAR UR22 Second Run"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR22_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR22_RefusedOnceThenRuns()
    var
        FirstMarker: Report "TxExec Update Marker";
        SecondMarker: Report "TxExec Update Marker";
    begin
        FirstMarker.SetMarker(74622201);
        asserterror FirstMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
        ClearLastError();
        SecondMarker.SetMarker(74622202);
        asserterror
        begin
            SecondMarker.Execute('');
            Error('ran');
        end;
        Assert.AreEqual('ran', GetLastErrorText(), 'The second report must have run.');
    end;

    [Test]
    procedure UR22_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73463 "TxAR UR23 TryFunction"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR23_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR23_TryFunction_Refused()
    var
        Succeeded: Boolean;
    begin
        Succeeded := TryExecute();
        Assert.IsFalse(Succeeded, 'The TryFunction must trap the refusal.');
        Assert.ExpectedError(RefusedTxt);
    end;

    [TryFunction]
    local procedure TryExecute()
    var
        UpdateMarker: Report "TxExec Update Marker";
    begin
        UpdateMarker.SetMarker(74622301);
        UpdateMarker.Execute('');
    end;
}

codeunit 73464 "TxAR UR24 FindFirst In Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR24_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR24_FindFirstThenExecute_Refused()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        if ALTBase.FindFirst() then;
        UpdateMarker.SetMarker(74622401);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73467 "TxAR UR25 Insert In Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR25_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR25_InsertThenExecute_Refused()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        ALTBase."Entry No." := 74622501;
        ALTBase.Insert();
        UpdateMarker.SetMarker(74622502);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73468 "TxAR UR26 Temp Insert In Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR26_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR26_TempInsertThenExecute_Refused()
    var
        TempALTBase: Record "ALT Base" temporary;
        UpdateMarker: Report "TxExec Update Marker";
    begin
        TempALTBase."Entry No." := 74622601;
        TempALTBase.Insert();
        UpdateMarker.SetMarker(74622602);
        asserterror UpdateMarker.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73469 "TxAR UR27E Set In Test Exec"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure UR27E_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR27E_SetUpdateThenExecute_Runs()
    var
        ALTBase: Record "ALT Base";
        UpdateMarker: Report "TxExec Update Marker";
    begin
        CurrentTransactionType(TransactionType::Update);
        UpdateMarker.SetMarker(74622701);
        UpdateMarker.Execute('');
        Assert.IsTrue(ALTBase.Get(74622701), 'The report must have run.');
    end;

    [Test]
    procedure UR27E_Step3_NextTestStartsAtUpdate()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
    end;
}

codeunit 73479 "TxAR UR29 Snapshot Report"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Snapshot.', Locked = true;

    [Test]
    procedure UR29_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR29_Execute_Refused()
    var
        SnapshotReport: Report "W3 Tx Snapshot";
    begin
        asserterror SnapshotReport.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73517 "TxAR UR30 Request Page Run"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR30_Step1_Nothing()
    begin
    end;

    // No RequestPageHandler: the run is refused before the request page opens.
    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR30_Run_RefusedBeforeRequestPage()
    var
        RefreshReport: Report "TxU Refresh Report";
    begin
        asserterror RefreshReport.Run();
        Assert.ExpectedError(RefusedTxt);
    end;
}

codeunit 73518 "TxAR UR30E Request Page Exec"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;

    [Test]
    procedure UR30E_Step1_Nothing()
    begin
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR30E_Execute_Refused()
    var
        RefreshReport: Report "TxU Refresh Report";
    begin
        asserterror RefreshReport.Execute('');
        Assert.ExpectedError(RefusedTxt);
    end;
}

// The type is set in the AutoRollback test itself and that test is the first one of its codeunit. Version difference: the 27
// series runs the report, later versions refuse it.
codeunit 73521 "TxAR UR33 Set In First Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
#if BC28PLUS
        RefusedTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.', Locked = true;
#endif

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure UR33_SetUpdateThenRun_FirstTest()
    var
#if not BC28PLUS
        ALTBase: Record "ALT Base";
#endif
        UpdateMarker: Report "TxExec Update Marker";
    begin
        CurrentTransactionType(TransactionType::Update);
        UpdateMarker.SetMarker(74623301);
#if BC28PLUS
        asserterror UpdateMarker.Run();
        Assert.ExpectedError(RefusedTxt);
#else
        UpdateMarker.Run();
        Assert.IsTrue(ALTBase.Get(74623301), 'The report must have run.');
#endif
    end;

    [Test]
    procedure UR33_Step2_TypeInTheNextTest()
    var
        TypeAtStart: Text;
    begin
        TypeAtStart := Format(CurrentTransactionType());
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
#if BC28PLUS
        Assert.AreEqual('UpdateNoLocks', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
#else
        Assert.AreEqual('Update', TypeAtStart, 'The type at the start of the test after the AutoRollback test.');
#endif
    end;
}
