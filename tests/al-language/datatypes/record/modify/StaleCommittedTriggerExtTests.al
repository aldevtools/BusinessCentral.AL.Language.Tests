// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: the objects of StaleCommittedTriggerObjects.al
// local object: codeunit 99626 "SWT Ext State" is the log of the one test codeunit here, 99635.
// Probe: al-runner issue 12735. Which code runs before a stale Modify of a committed row raises: a table extension's
// OnBeforeModify, OnModify or OnAfterModify, the table's OnModify and the database events, with and without RunTrigger. Each
// expected value is the error code, text and log BC produced on BC 29.0.
// BC versions: 27+

codeunit 99626 "SWT Ext State"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Add(T: Text)
    begin
        Log += T + ';';
    end;

    procedure Clear_()
    begin
        Log := '';
    end;

    procedure Verify(Expected: Text)
    var
        Actual: Text;
    begin
        if GetLastErrorText() = 'NONE' then
            Actual := 'NONE'
        else
            Actual := GetLastErrorCode() + ' ' + GetLastErrorText();
        Actual += '|' + Log;
        if Actual <> Expected then
            Error('expected [%1] but got [%2]', Expected, Actual);
    end;

    procedure Changed(TableName: Text): Text
    begin
        exit('The changes to the ' + TableName + ' record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;
}

codeunit 99635 "SWT Ext Tests"
{
    Subtype = Test;

    var
        State: Codeunit "SWT Ext State";

    local procedure XB(Run: Boolean)
    var
        A: Record "SWT XB";
        B: Record "SWT XB";
    begin
        A.DeleteAll();
        A.PK := 'A';
        A.Insert();
        Commit();
        asserterror
        begin
            B.Get('A');
            A.Get('A');
            A.N += 1;
            A.Modify(false);
            State.Clear_();
            B.N += 10;
            B.Modify(Run);
            Error('NONE');
        end;
    end;

    local procedure XO(Run: Boolean)
    var
        A: Record "SWT XO";
        B: Record "SWT XO";
    begin
        A.DeleteAll();
        A.PK := 'A';
        A.Insert();
        Commit();
        asserterror
        begin
            B.Get('A');
            A.Get('A');
            A.N += 1;
            A.Modify(false);
            State.Clear_();
            B.N += 10;
            B.Modify(Run);
            Error('NONE');
        end;
    end;

    local procedure XA(Run: Boolean)
    var
        A: Record "SWT XA";
        B: Record "SWT XA";
    begin
        A.DeleteAll();
        A.PK := 'A';
        A.Insert();
        Commit();
        asserterror
        begin
            B.Get('A');
            A.Get('A');
            A.N += 1;
            A.Modify(false);
            State.Clear_();
            B.N += 10;
            B.Modify(Run);
            Error('NONE');
        end;
    end;

    local procedure TA(Run: Boolean)
    var
        A: Record "SWT TA";
        B: Record "SWT TA";
    begin
        A.DeleteAll();
        A.PK := 'A';
        A.Insert();
        Commit();
        asserterror
        begin
            B.Get('A');
            A.Get('A');
            A.N += 1;
            A.Modify(false);
            State.Clear_();
            B.N += 10;
            B.Modify(Run);
            Error('NONE');
        end;
    end;

    local procedure All_(Run: Boolean)
    var
        A: Record "SWT All";
        B: Record "SWT All";
    begin
        A.DeleteAll();
        A.PK := 'A';
        A.Insert();
        Commit();
        asserterror
        begin
            B.Get('A');
            A.Get('A');
            A.N += 1;
            A.Modify(false);
            State.Clear_();
            B.N += 10;
            B.Modify(Run);
            Error('NONE');
        end;
    end;

    local procedure VerifyChanged(TableName: Text; Log: Text)
    begin
        State.Verify('DB:RecordChanged ' + State.Changed(TableName) + '|' + Log);
    end;

    [Test]
    procedure ExtBefore_False()
    begin
        XB(false);
        VerifyChanged('SWT XB', '');
    end;

    [Test]
    procedure ExtBefore_True()
    begin
        XB(true);
        VerifyChanged('SWT XB', 'XBefore;');
    end;

    [Test]
    procedure ExtOn_False()
    begin
        XO(false);
        VerifyChanged('SWT XO', '');
    end;

    [Test]
    procedure ExtOn_True()
    begin
        XO(true);
        VerifyChanged('SWT XO', 'XOn;');
    end;

    [Test]
    procedure ExtAfter_False()
    begin
        XA(false);
        VerifyChanged('SWT XA', '');
    end;

    [Test]
    procedure ExtAfter_True()
    begin
        XA(true);
        VerifyChanged('SWT XA', '');
    end;

    [Test]
    procedure TableOn_ExtAfter_False()
    begin
        TA(false);
        VerifyChanged('SWT TA', '');
    end;

    [Test]
    procedure TableOn_ExtAfter_True()
    begin
        TA(true);
        VerifyChanged('SWT TA', 'T;');
    end;

    [Test]
    procedure All_False()
    begin
        All_(false);
        VerifyChanged('SWT All', 'EvBefore;');
    end;

    [Test]
    procedure All_True()
    begin
        All_(true);
        VerifyChanged('SWT All', 'EvBefore;XBefore;T;XOn;');
    end;
}
