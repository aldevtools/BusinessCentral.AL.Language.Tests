// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Permissions Mock (131006) from the dependency; the tables and operation codeunits of XApp A, B and C
//   (tests/al-language-xapp-*/PaXa*.al, 99660-99729); own table 99640 and permission sets "LT PEN R" and "LT PEN None" below.
// Probe: al-runtime-rs, planned move of tables into a second app (corpus support app). Which app name does the permission error print:
//   "Sorry, the current permissions prevented the action. (TableData <id> <table> <Read|Insert|Modify|Delete>: <app name>)"?
//   The table of the error is one of: a table of this app, of XApp A (same publisher as this app), of XApp B or C (other publishers,
//   dependency apps), and Base Application's "Payment Method". The code that does the operation is in this app, in XApp A, B or C
//   (a record reference passed to a codeunit of that app), or the test codeunit itself (typed Record).
//   Read is denied by the set "LT PEN None", Insert, Modify and Delete by the set "LT PEN R" (read only), both through Permissions Mock.Set.
//   Rows of the Base Application table are never written: its insert, modify and delete are denied before anything is written.
// Facts (BC 27.5, 28.5, 29.0; the facts are in the Expect lines below): the app name is the name of the app whose code does the operation, not the
//   name of the app that owns the table. A table of XApp A, B, C, Base Application or this app prints this app's name when this app's code does
//   the operation, and the name of XApp A, B or C when the operation is done by a codeunit of that app. Publisher plays no part.
// BC versions: 27, 28, 29
// local object: the table, the permission sets and the codeunits are the thing under test; the error text names them (standing rule 2).

table 99640 "LT PEN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[10]) { }
        field(2; Val; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

permissionset 99641 "LT PEN R"
{
    Assignable = true;
    Permissions = tabledata "LT PEN Row" = r, tabledata "LT PEN A Row" = r, tabledata "LT PEN B Row" = r, tabledata "LT PEN C Row" = r, tabledata "Payment Method" = r;
}

permissionset 99642 "LT PEN None"
{
    Assignable = true;
    Permissions = tabledata "Payment Terms" = r;
}

// Runs one operation on the record reference it gets, so the operation is done by code of this app.
codeunit 99643 "LT PEN Main Ops"
{
    procedure Exec(var R: RecordRef; Op: Integer)
    begin
        case Op of
            1:
                R.FindFirst();
            2:
                R.Insert();
            3:
                R.Modify();
            4:
                R.Delete();
        end;
    end;
}

// Seeds, assigns the permission set and does one operation through the record reference passed to the codeunit of the caller app.
codeunit 99644 "LT PEN Helper"
{
    var
        Mock: Codeunit "Permissions Mock";
        MainOps: Codeunit "LT PEN Main Ops";
        AOps: Codeunit "LT PEN A Ops";
        BOps: Codeunit "LT PEN B Ops";
        COps: Codeunit "LT PEN C Ops";

    procedure Reset()
    var
        M: Record "LT PEN Row";
        A: Record "LT PEN A Row";
        B: Record "LT PEN B Row";
        C: Record "LT PEN C Row";
    begin
        if Mock.IsStarted() then
            Mock.Stop();
        M.DeleteAll();
        A.DeleteAll();
        B.DeleteAll();
        C.DeleteAll();
        DeletePaymentMethodRows();
        Mock.Start();
    end;

    // The cases never write to Payment Method: a runner that did not deny the operation would leave A1 or A2 in the shared database.
    procedure DeletePaymentMethodRows()
    var
        PaymentMethod: Record "Payment Method";
    begin
        PaymentMethod.SetFilter(Code, 'A1|A2');
        PaymentMethod.DeleteAll();
    end;

    // Observes the four operations on the table, done by the code of the caller app (Main, A, B or C).
    procedure Cases(var Observer: Codeunit "Probe Observer"; Caller: Text; TableNo: Integer)
    var
        R: RecordRef;
        Op: Integer;
    begin
        for Op := 1 to 4 do begin
            Reset();
            R.Open(TableNo);
            R.Init();
            R.Field(1).Value := 'A1';
            if TableNo <> Database::"Payment Method" then
                R.Insert();
            R.Init();
            R.Field(1).Value := 'A2';
            case Op of
                1:
                    begin
                        R.Close();
                        R.Open(TableNo);
                        Mock.Set('LT PEN None');
                    end;
                2:
                    Mock.Set('LT PEN R');
                3:
                    begin
                        Position(R);
                        R.Field(2).Value := 'y';
                        Mock.Set('LT PEN R');
                    end;
                4:
                    begin
                        Position(R);
                        Mock.Set('LT PEN R');
                    end;
            end;
            asserterror Run(Caller, R, Op);
            Observer.ObserveError('op' + Format(Op));
            Mock.ClearAssignments();
            R.Close();
        end;
        Mock.Stop();
        DeletePaymentMethodRows();
    end;

    local procedure Position(var R: RecordRef)
    begin
        if R.Number = Database::"Payment Method" then begin
            R.Init();
            R.Field(1).Value := 'A1';
        end else
            R.FindFirst();
    end;

    local procedure Run(Caller: Text; var R: RecordRef; Op: Integer)
    begin
        case Caller of
            'Main':
                MainOps.Exec(R, Op);
            'A':
                AOps.Exec(R, Op);
            'B':
                BOps.Exec(R, Op);
            'C':
                COps.Exec(R, Op);
        end;
    end;
}

codeunit 99645 "LT PEN Caller Main"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT PEN Helper";

    [Test]
    procedure Caller_Main_Table_Main()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'Main', Database::"LT PEN Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_Main_Table_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'Main', Database::"LT PEN A Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_Main_Table_B()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'Main', Database::"LT PEN B Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_Main_Table_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'Main', Database::"LT PEN C Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_Main_Table_Pm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'Main', Database::"Payment Method");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;
}

codeunit 99646 "LT PEN Caller A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT PEN Helper";

    [Test]
    procedure Caller_A_Table_Main()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'A', Database::"LT PEN Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Read: AL Language XApp A)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Insert: AL Language XApp A)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Modify: AL Language XApp A)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Delete: AL Language XApp A)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_A_Table_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'A', Database::"LT PEN A Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Read: AL Language XApp A)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Insert: AL Language XApp A)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Modify: AL Language XApp A)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Delete: AL Language XApp A)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_A_Table_B()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'A', Database::"LT PEN B Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Read: AL Language XApp A)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Insert: AL Language XApp A)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Modify: AL Language XApp A)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Delete: AL Language XApp A)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_A_Table_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'A', Database::"LT PEN C Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Read: AL Language XApp A)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Insert: AL Language XApp A)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Modify: AL Language XApp A)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Delete: AL Language XApp A)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_A_Table_Pm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'A', Database::"Payment Method");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Read: AL Language XApp A)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Insert: AL Language XApp A)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Modify: AL Language XApp A)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Delete: AL Language XApp A)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;
}

codeunit 99647 "LT PEN Caller B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT PEN Helper";

    [Test]
    procedure Caller_B_Table_Main()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'B', Database::"LT PEN Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Read: AL Language XApp B)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Insert: AL Language XApp B)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Modify: AL Language XApp B)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Delete: AL Language XApp B)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_B_Table_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'B', Database::"LT PEN A Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Read: AL Language XApp B)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Insert: AL Language XApp B)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Modify: AL Language XApp B)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Delete: AL Language XApp B)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_B_Table_B()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'B', Database::"LT PEN B Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Read: AL Language XApp B)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Insert: AL Language XApp B)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Modify: AL Language XApp B)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Delete: AL Language XApp B)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_B_Table_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'B', Database::"LT PEN C Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Read: AL Language XApp B)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Insert: AL Language XApp B)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Modify: AL Language XApp B)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Delete: AL Language XApp B)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_B_Table_Pm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'B', Database::"Payment Method");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Read: AL Language XApp B)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Insert: AL Language XApp B)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Modify: AL Language XApp B)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Delete: AL Language XApp B)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;
}

codeunit 99648 "LT PEN Caller C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT PEN Helper";

    [Test]
    procedure Caller_C_Table_Main()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'C', Database::"LT PEN Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Read: AL Language XApp C)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Insert: AL Language XApp C)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Modify: AL Language XApp C)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Delete: AL Language XApp C)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_C_Table_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'C', Database::"LT PEN A Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Read: AL Language XApp C)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Insert: AL Language XApp C)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Modify: AL Language XApp C)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Delete: AL Language XApp C)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_C_Table_B()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'C', Database::"LT PEN B Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Read: AL Language XApp C)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Insert: AL Language XApp C)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Modify: AL Language XApp C)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Delete: AL Language XApp C)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_C_Table_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'C', Database::"LT PEN C Row");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Read: AL Language XApp C)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Insert: AL Language XApp C)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Modify: AL Language XApp C)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Delete: AL Language XApp C)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Caller_C_Table_Pm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Cases(Observer, 'C', Database::"Payment Method");
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Read: AL Language XApp C)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Insert: AL Language XApp C)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Modify: AL Language XApp C)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Delete: AL Language XApp C)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;
}

codeunit 99649 "LT PEN Typed"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT PEN Helper";
        Mock: Codeunit "Permissions Mock";

    [Test]
    procedure Typed_Record_Main()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PEN Row";
        Op: Integer;
    begin
        for Op := 1 to 4 do begin
            Helper.Reset();
            Rec.Init();
            Rec.Id := 'A1';
            Rec.Insert();
            Rec.Init();
            Rec.Id := 'A2';
            case Op of
                1:
                    begin
                        Rec.Reset();
                        Mock.Set('LT PEN None');
                        asserterror Rec.FindFirst();
                    end;
                2:
                    begin
                        Mock.Set('LT PEN R');
                        asserterror Rec.Insert();
                    end;
                3:
                    begin
                        Rec.Get('A1');
                        Rec.Val := 'y';
                        Mock.Set('LT PEN R');
                        asserterror Rec.Modify();
                    end;
                4:
                    begin
                        Rec.Get('A1');
                        Mock.Set('LT PEN R');
                        asserterror Rec.Delete();
                    end;
            end;
            Observer.ObserveError('op' + Format(Op));
            Mock.ClearAssignments();
        end;
        Mock.Stop();
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99640 LT PEN Row Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Record_A()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PEN A Row";
        Op: Integer;
    begin
        for Op := 1 to 4 do begin
            Helper.Reset();
            Rec.Init();
            Rec.Id := 'A1';
            Rec.Insert();
            Rec.Init();
            Rec.Id := 'A2';
            case Op of
                1:
                    begin
                        Rec.Reset();
                        Mock.Set('LT PEN None');
                        asserterror Rec.FindFirst();
                    end;
                2:
                    begin
                        Mock.Set('LT PEN R');
                        asserterror Rec.Insert();
                    end;
                3:
                    begin
                        Rec.Get('A1');
                        Rec.Val := 'y';
                        Mock.Set('LT PEN R');
                        asserterror Rec.Modify();
                    end;
                4:
                    begin
                        Rec.Get('A1');
                        Mock.Set('LT PEN R');
                        asserterror Rec.Delete();
                    end;
            end;
            Observer.ObserveError('op' + Format(Op));
            Mock.ClearAssignments();
        end;
        Mock.Stop();
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99660 LT PEN A Row Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Record_B()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PEN B Row";
        Op: Integer;
    begin
        for Op := 1 to 4 do begin
            Helper.Reset();
            Rec.Init();
            Rec.Id := 'A1';
            Rec.Insert();
            Rec.Init();
            Rec.Id := 'A2';
            case Op of
                1:
                    begin
                        Rec.Reset();
                        Mock.Set('LT PEN None');
                        asserterror Rec.FindFirst();
                    end;
                2:
                    begin
                        Mock.Set('LT PEN R');
                        asserterror Rec.Insert();
                    end;
                3:
                    begin
                        Rec.Get('A1');
                        Rec.Val := 'y';
                        Mock.Set('LT PEN R');
                        asserterror Rec.Modify();
                    end;
                4:
                    begin
                        Rec.Get('A1');
                        Mock.Set('LT PEN R');
                        asserterror Rec.Delete();
                    end;
            end;
            Observer.ObserveError('op' + Format(Op));
            Mock.ClearAssignments();
        end;
        Mock.Stop();
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99680 LT PEN B Row Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Record_C()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PEN C Row";
        Op: Integer;
    begin
        for Op := 1 to 4 do begin
            Helper.Reset();
            Rec.Init();
            Rec.Id := 'A1';
            Rec.Insert();
            Rec.Init();
            Rec.Id := 'A2';
            case Op of
                1:
                    begin
                        Rec.Reset();
                        Mock.Set('LT PEN None');
                        asserterror Rec.FindFirst();
                    end;
                2:
                    begin
                        Mock.Set('LT PEN R');
                        asserterror Rec.Insert();
                    end;
                3:
                    begin
                        Rec.Get('A1');
                        Rec.Val := 'y';
                        Mock.Set('LT PEN R');
                        asserterror Rec.Modify();
                    end;
                4:
                    begin
                        Rec.Get('A1');
                        Mock.Set('LT PEN R');
                        asserterror Rec.Delete();
                    end;
            end;
            Observer.ObserveError('op' + Format(Op));
            Mock.ClearAssignments();
        end;
        Mock.Stop();
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 99725 LT PEN C Row Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Typed_Record_Pm()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "Payment Method";
        Op: Integer;
    begin
        for Op := 1 to 4 do begin
            Helper.Reset();
            Rec.Init();
            Rec.Code := 'A1';

            Rec.Init();
            Rec.Code := 'A2';
            case Op of
                1:
                    begin
                        Rec.Reset();
                        Mock.Set('LT PEN None');
                        asserterror Rec.FindFirst();
                    end;
                2:
                    begin
                        Mock.Set('LT PEN R');
                        asserterror Rec.Insert();
                    end;
                3:
                    begin
                        Rec.Init(); Rec.Code := 'A1';
                        Rec.Description := 'y';
                        Mock.Set('LT PEN R');
                        asserterror Rec.Modify();
                    end;
                4:
                    begin
                        Rec.Init(); Rec.Code := 'A1';
                        Mock.Set('LT PEN R');
                        asserterror Rec.Delete();
                    end;
            end;
            Observer.ObserveError('op' + Format(Op));
            Mock.ClearAssignments();
        end;
        Mock.Stop();
        Helper.DeletePaymentMethodRows();
        Observer.Expect('op1|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Read: AL Language Coverage Tests)');
        Observer.Expect('op1|code', 'DB:ClientReadDenied');
        Observer.Expect('op2|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Insert: AL Language Coverage Tests)');
        Observer.Expect('op2|code', 'DB:ClientInsertDenied');
        Observer.Expect('op3|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Modify: AL Language Coverage Tests)');
        Observer.Expect('op3|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4|text', 'Sorry, the current permissions prevented the action. (TableData 289 Payment Method Delete: AL Language Coverage Tests)');
        Observer.Expect('op4|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;
}
