// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// What code of a header control (OnValidate) and of an action sees in Rec and xRec on the blank new line that a header filter leaves the
//   cursor on, and on a stored row of the same view (the control cells). Fixtures: ListHeaderFilterNewLineCodeObjects.al.

codeunit 80143 "HFK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HFK Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Kind: Integer)
    var
        Row: Record "HFK Row";
    begin
        Row.DeleteAll();
        AddRow('A0', 1);
        AddRow('B1', 3);
        AddRow('B2', 3);
        AddRow('B3', 3);
        Log.Start(Kind);
    end;

    local procedure AddRow(No: Code[20]; Batch: Integer)
    var
        Row: Record "HFK Row";
    begin
        Row."No." := No;
        Row.Batch := Batch;
        Row.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Row: Record "HFK Row";
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '=' + Format(Row.Batch) + Row.Note + ',';
            until Row.Next() = 0;
    end;

    [Test]
    procedure NewLine_OnValidate_Get()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code Get.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(1);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'No:;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_FindEq()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code FindEq.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(2);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'No:;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_Modify()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code Modify.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(3);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'No;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_ModifyErr()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code ModifyErr.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(4);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.CodeCtl.SetValue(7);
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'Validation error for Field: CodeCtl,  Message = ''The HFK Row does not exist. Identification fields and values: No.=''''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_ModNote()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code ModNote.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(5);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.CodeCtl.SetValue(7);
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'Validation error for Field: CodeCtl,  Message = ''The HFK Row does not exist. Identification fields and values: No.=''''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_Read()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code Read.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(6);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', '[/0/]Yes ;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_XRec()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code XRec.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(8);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', '[/0/]Yes;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_OtherMod()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code OtherMod.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(9);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.CodeCtl.SetValue(7);
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'Validation error for Field: CodeCtl,  Message = ''The HFK Row does not exist. Identification fields and values: No.=''''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_OtherModErr()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code OtherModErr.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(10);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.CodeCtl.SetValue(7);
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'Validation error for Field: CodeCtl,  Message = ''The HFK Row does not exist. Identification fields and values: No.=''''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_OtherModOnly()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code OtherModOnly.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(11);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.CodeCtl.SetValue(7);
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'Validation error for Field: CodeCtl,  Message = ''The HFK Row does not exist. Identification fields and values: No.=''''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnValidate_OtherDel()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnValidate of the header control with code OtherDel.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(12);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.CodeCtl.SetValue(7);
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'Validation error for Field: CodeCtl,  Message = ''The HFK Row does not exist. Identification fields and values: No.=''''''');
        Observer.Verify();
    end;

    [Test]
    procedure Row_OnValidate_Modify()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, First, then OnValidate of the header control with code Modify.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(3);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.First();
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'Yes;');
        Observer.Expect('line', 'B1,3,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Row_OnValidate_Read()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, First, then OnValidate of the header control with code Read.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(6);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.First();
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', '[B1/3/]No ;');
        Observer.Expect('line', 'B1,3,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Row_OnValidate_XRec()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, First, then OnValidate of the header control with code XRec.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(8);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.First();
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', '[B1/3/]No;');
        Observer.Expect('line', 'B1,3,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Row_OnValidate_OtherModOnly()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, First, then OnValidate of the header control with code OtherModOnly.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(11);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.First();
        P.CodeCtl.SetValue(7);
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'm;');
        Observer.Expect('line', 'B1,3,');
        Observer.Expect('stored', 'A0=1,B1=3om,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_Get()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code Get.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(1);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'No:;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_FindEq()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code FindEq.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(2);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'No:;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_Modify()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code Modify.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(3);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'No;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_ModifyErr()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code ModifyErr.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(4);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.Act.Invoke();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The HFK Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_ModNote()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code ModNote.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(5);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.Act.Invoke();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The HFK Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_Read()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code Read.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(6);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', '[/0/]Yes ;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_XRec()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code XRec.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(8);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', '[/0/]Yes;');
        Observer.Expect('line', ',0,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_OtherMod()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code OtherMod.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(9);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.Act.Invoke();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The HFK Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_OtherModErr()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code OtherModErr.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(10);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.Act.Invoke();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The HFK Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_OtherModOnly()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code OtherModOnly.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(11);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.Act.Invoke();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The HFK Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_OnAction_OtherDel()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, then OnAction of the action with code OtherDel.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(12);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        asserterror P.Act.Invoke();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The HFK Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure Row_OnAction_Modify()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, First, then OnAction of the action with code Modify.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(3);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.First();
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'Yes;');
        Observer.Expect('line', 'B1,3,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Row_OnAction_Read()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, First, then OnAction of the action with code Read.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(6);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.First();
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', '[B1/3/]No ;');
        Observer.Expect('line', 'B1,3,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Row_OnAction_XRec()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, First, then OnAction of the action with code XRec.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(8);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.First();
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', '[B1/3/]No;');
        Observer.Expect('line', 'B1,3,');
        Observer.Expect('stored', 'A0=1,B1=3,B2=3,B3=3,');
        Observer.Verify();
    end;

    [Test]
    procedure Row_OnAction_OtherModOnly()
    // CLAIM: page HFK Rows, OpenEdit on a view without rows, header filter 3, First, then OnAction of the action with code OtherModOnly.
    var
        P: TestPage "HFK Rows";
    begin
        Initialize(11);
        P.OpenEdit();
        P.BatchCtl.SetValue(3);
        P.First();
        P.Act.Invoke();
        Observer.Observe('code', Log.Take());
        Observer.Observe('line', P.NoCtl.Value() + ',' + P.RowBatchCtl.Value() + ',' + P.NoteCtl.Value());
        P.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('code', 'm;');
        Observer.Expect('line', 'B1,3,om');
        Observer.Expect('stored', 'A0=1,B1=3om,B2=3,B3=3,');
        Observer.Verify();
    end;
}
