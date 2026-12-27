// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidTriggerActsObjects.al
// Probe (al-runner issue 6924, pull request 11114): what OnInsert or an OnBeforeInsertEvent subscriber does with Rec
//   before Rec.Modify(), and whether the Modify (or a Rename) raises the SystemId error, finds no row or returns.
//   SidTriggerActs_Get_* / _Fresh_*: the variable read row OUT before the Insert, or is new; the act is in OnInsert.
//   _Page*, _Card*: the Insert of a new row of a page. _Subscriber_*: the Rename is in the subscriber itself.
//   _Called*, _SubscriberCalled*: the act and the Modify are in a procedure of another codeunit that OnInsert or the
//   subscriber calls with Rec by var.
//   The first assert compares the whole error text (NOERR = no error), the second what ran, in order.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

codeunit 80613 "LT XN7T Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "LT XN7T State";

    local procedure Seed()
    var
        Row: Record "LT XN7T Row";
    begin
        State.Arm('', '');
        ClearLastError();
        Row.DeleteAll();
        Row.Init();
        Row.K := 'OTH';
        Row.Insert();
        Row.Init();
        Row.K := 'OUT';
        Clear(Row.SystemId);
        Row.Insert();
        Commit();
    end;

    local procedure Observe(WantError: Text; WantLog: Text)
    var
        Raised: Text;
        Log: Text;
    begin
        Raised := GetLastErrorText();
        Log := State.Take();
        State.Arm('', '');
        Assert.AreEqual(WantError, Raised, 'error');
        Assert.AreEqual(WantLog, Log, 'what ran');
    end;

    [Test]
    procedure SidTriggerActs_Get_None()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'None');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_SetRecFilter()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'SetRecFilter');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_Reset()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'Reset');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_SetCurrentKey()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'SetCurrentKey');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_RenameIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'RenameIf');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_Get_RenameRaw()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'RenameRaw');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_Get_DeleteIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'DeleteIf');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_DeleteRaw()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'DeleteRaw');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,');
    end;

    [Test]
    procedure SidTriggerActs_Get_DeleteTrueIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'DeleteTrueIf');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_SetRange()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'SetRange');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_FindNone()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'FindNone');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_FindOther()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'FindOther');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_AsgSrc()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'AsgSrc');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_AsgSrcSid()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'AsgSrcSid');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_AsgSrcKey()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'AsgSrcKey');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('NOERR', 'in,acted,modified OTH,');
    end;

    [Test]
    procedure SidTriggerActs_Get_AsgFresh()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'AsgFresh');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_AsgFreshSid()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'AsgFreshSid');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_CopySrc()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'CopySrc');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_TfSrc()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'TfSrc');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_TfSrcNoKey()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'TfSrcNoKey');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_TfFresh()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'TfFresh');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_RefSet()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'RefSet');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Get_GetNewSid()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'GetNewSid');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Fresh_None()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Trigger', 'None');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Fresh_AsgSrc()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Trigger', 'AsgSrc');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Fresh_AsgSrcSid()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Trigger', 'AsgSrcSid');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Fresh_TfSrc()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Trigger', 'TfSrc');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Fresh_GetNewSid()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Trigger', 'GetNewSid');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Fresh_CopySrc()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Trigger', 'CopySrc');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Fresh_RefSet()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Trigger', 'RefSet');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_Fresh_FindOther()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Trigger', 'FindOther');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_PageStood_None()
    var
        List: TestPage "LT XN7T List";
    begin
        Seed();
        asserterror begin
            List.OpenEdit();
            List.GoToKey('OUT');
            List.New();
            List.K.SetValue('NEW');
            List.Val.SetValue('buf');
            State.Arm('Trigger', 'None');
            List.First();
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_PageOpenNew_None()
    var
        List: TestPage "LT XN7T List";
    begin
        Seed();
        asserterror begin
            List.OpenNew();
            List.K.SetValue('NEW');
            List.Val.SetValue('buf');
            State.Arm('Trigger', 'None');
            List.Close();
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_CardStood_None()
    var
        Card: TestPage "LT XN7T Card";
    begin
        Seed();
        asserterror begin
            Card.OpenEdit();
            Card.GoToKey('OUT');
            Card.New();
            Card.K.SetValue('NEW');
            Card.Val.SetValue('buf');
            State.Arm('Trigger', 'None');
            Card.Close();
            Error('NOERR');
        end;
        Observe('NOERR', 'OnModify NEW,');
    end;

    [Test]
    procedure SidTriggerActs_PageStood_PSidOther()
    var
        List: TestPage "LT XN7T List";
    begin
        Seed();
        asserterror begin
            List.OpenEdit();
            List.GoToKey('OUT');
            List.New();
            List.K.SetValue('NEW');
            List.Val.SetValue('buf');
            State.Arm('Trigger', 'PSidOther');
            List.First();
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_PageOpenNew_PSidOther()
    var
        List: TestPage "LT XN7T List";
    begin
        Seed();
        asserterror begin
            List.OpenNew();
            List.K.SetValue('NEW');
            List.Val.SetValue('buf');
            State.Arm('Trigger', 'PSidOther');
            List.Close();
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_CardStood_PSidOther()
    var
        Card: TestPage "LT XN7T Card";
    begin
        Seed();
        asserterror begin
            Card.OpenEdit();
            Card.GoToKey('OUT');
            Card.New();
            Card.K.SetValue('NEW');
            Card.Val.SetValue('buf');
            State.Arm('Trigger', 'PSidOther');
            Card.Close();
            Error('NOERR');
        end;
        Observe('NOERR', 'OnModify NEW,');
    end;

    [Test]
    procedure SidTriggerActs_PageStood_PSidNew()
    var
        List: TestPage "LT XN7T List";
    begin
        Seed();
        asserterror begin
            List.OpenEdit();
            List.GoToKey('OUT');
            List.New();
            List.K.SetValue('NEW');
            List.Val.SetValue('buf');
            State.Arm('Trigger', 'PSidNew');
            List.First();
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_PageOpenNew_PSidNew()
    var
        List: TestPage "LT XN7T List";
    begin
        Seed();
        asserterror begin
            List.OpenNew();
            List.K.SetValue('NEW');
            List.Val.SetValue('buf');
            State.Arm('Trigger', 'PSidNew');
            List.Close();
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_CardStood_PSidNew()
    var
        Card: TestPage "LT XN7T Card";
    begin
        Seed();
        asserterror begin
            Card.OpenEdit();
            Card.GoToKey('OUT');
            Card.New();
            Card.K.SetValue('NEW');
            Card.Val.SetValue('buf');
            State.Arm('Trigger', 'PSidNew');
            Card.Close();
            Error('NOERR');
        end;
        Observe('NOERR', 'OnModify NEW,');
    end;

    [Test]
    procedure SidTriggerActs_Subscriber_RenameRaw()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Subscriber', 'RenameRaw');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_Subscriber_RenameIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Subscriber', 'RenameIf');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_Get_RenameExisting()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'RenameExisting');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''OTH''', 'in,OnBeforeRenameEvent OTH,OnRename OTH,');
    end;

    [Test]
    procedure SidTriggerActs_Get_RenameExistingIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'RenameExistingIf');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''OTH''', 'in,OnBeforeRenameEvent OTH,OnRename OTH,');
    end;

    [Test]
    procedure SidTriggerActs_Get_RenameSameKey()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Trigger', 'RenameSameKey');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,OnBeforeRenameEvent NEW,OnRename NEW,');
    end;

    [Test]
    procedure SidTriggerActs_CalledGet_RenameRaw()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Called', 'RenameRaw');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_CalledGet_RenameIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Called', 'RenameIf');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_SubscriberCalledGet_RenameRaw()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('SubscriberCalled', 'RenameRaw');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_SubscriberCalledGet_RenameIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('SubscriberCalled', 'RenameIf');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_CalledGet_RenameExisting()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Called', 'RenameExisting');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''OTH''', 'in,OnBeforeRenameEvent OTH,OnRename OTH,');
    end;

    [Test]
    procedure SidTriggerActs_CalledGet_RenameExistingIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Called', 'RenameExistingIf');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''OTH''', 'in,OnBeforeRenameEvent OTH,OnRename OTH,');
    end;

    [Test]
    procedure SidTriggerActs_CalledGet_RenameSameKey()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Called', 'RenameSameKey');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,OnBeforeRenameEvent NEW,OnRename NEW,');
    end;

    [Test]
    procedure SidTriggerActs_CalledFresh_RenameRaw()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Called', 'RenameRaw');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_CalledFresh_GetNewSid()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Called', 'GetNewSid');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,OnModify NEW,');
    end;

    [Test]
    procedure SidTriggerActs_CalledFresh_GetNewSidRename()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Called', 'GetNewSidRename');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_CalledFresh_GetInit()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('Called', 'GetInit');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_SubscriberCalledFresh_RenameRaw()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('SubscriberCalled', 'RenameRaw');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_SubscriberCalledFresh_GetNewSid()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('SubscriberCalled', 'GetNewSid');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''NEW''', 'in,acted,OnModify NEW,');
    end;

    [Test]
    procedure SidTriggerActs_SubscriberCalledFresh_GetNewSidRename()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('SubscriberCalled', 'GetNewSidRename');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('You cannot change the value of the SystemId field.\\Table: LT XN7T Row\\Identification fields and values:\K=''R2''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_SubscriberCalledFresh_GetInit()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.K := 'NEW';
            State.Arm('SubscriberCalled', 'GetInit');
            Row.Insert(true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,acted,');
    end;

    [Test]
    procedure SidTriggerActs_CalledGet_SameId_RenameRaw()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Called', 'RenameRaw');
            Row.Insert(true, true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,OnBeforeRenameEvent R2,OnRename R2,');
    end;

    [Test]
    procedure SidTriggerActs_CalledGet_SameId_RenameIf()
    var
        Row: Record "LT XN7T Row";
    begin
        Seed();
        asserterror begin
            Row.Get('OUT');
            Row.K := 'NEW';
            State.Arm('Called', 'RenameIf');
            Row.Insert(true, true);
            Error('NOERR');
        end;
        Observe('The LT XN7T Row does not exist. Identification fields and values: K=''NEW''', 'in,OnBeforeRenameEvent R2,OnRename R2,acted,');
    end;
}
