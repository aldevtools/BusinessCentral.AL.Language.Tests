// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// The one-character rule of case 6220 does not depend on what else the method has: AL0133 is the only
// error with TransactionModel or TestPermissions beside it, on a local and on an internal method.
codeunit 50000 "MNC Test"
{
    Subtype = Test;

    [Test]
    [HandlerFunctions('M')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure WithTransactionModel()
    begin
    end;

    [Test]
    [HandlerFunctions('M')]
    [TestPermissions(TestPermissions::Disabled)]
    procedure WithTestPermissions()
    begin
    end;

    [HandlerFunctions('M')]
    local procedure LocalRoutine()
    begin
    end;

    [Test]
    [HandlerFunctions('M')]
    internal procedure InternalRoutine()
    begin
    end;

    [MessageHandler]
    procedure M(Message: Text[1024])
    begin
    end;
}
