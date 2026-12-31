// The line a page with OnInsertRecord saves, and where the page stands after it. Each expected text is BC 28.5's own answer.
// Scope: in-scope
// Fixtures used: ASN Oi Row, ASN Oi Head, ASN Oi Hook and the ASN Oi pages (AsnOnInsertObjects.al)
// BC versions: 27.5+
codeunit 94544 "ASN Oi Tests"
{
    Subtype = Test;

    [Test]
    procedure OI_L_T_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:20000 N2:30000  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:13332 N1:20000  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:15000 N2:17500 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:50000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_T_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_F_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:20000 N2:30000  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:13332 N1:20000  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:15000 N2:17500 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:50000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FIns_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:17000 N2:27000  log I20000x0t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:11332 N1:17000  log I20000x0t I11332x17000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 N2:18500 R2:20000 R3:30000  log I15000x10000t I18500x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 17000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:13500 N1:17000 R2:20000 R3:30000  log I15000x10000t I13500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 R2:20000 N2:27000 R3:30000  log I40000x30000t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 17000/N1 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K17_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:25000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:25000 N2:35000  log I20000x0t I35000x25000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:25000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:16666 N1:25000  log I20000x0t I16666x25000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then The line cannot be split. log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 25000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:17500 R2:20000 N1:25000 R3:30000  log I15000x10000t I17500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 N1:25000 R3:30000 N2:35000  log I40000x30000t I35000x25000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 25000/N1 0/ 0/  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_K25_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:17000 N2:27000  log I20000x0t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:11332 N1:17000  log I20000x0t I11332x17000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 N2:18500 R2:20000 R3:30000  log I15000x10000t I18500x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 17000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:13500 N1:17000 R2:20000 R3:30000  log I15000x10000t I13500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 R2:20000 N2:27000 R3:30000  log I40000x30000t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 17000/N1 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FK17_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows S:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 19000/N2  then rows N2:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 19000/S  then rows S:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 19000/S 0/N2  then rows S:19000 N1:20000 N2:29000  log I20000x0t I29000x19000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 14000/N2  then rows R1:10000 N2:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 14000/S 0/ 0/  then rows R1:10000 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 S:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 39000/N2  then rows R1:10000 R2:20000 R3:30000 N2:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 39000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 S:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecA_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 S:39000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000 S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 21000/N2  then rows N1:20000 N2:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 21000/S  then rows N1:20000 S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 21000/S 0/N2  then rows N1:20000 S:21000 N2:31000  log I20000x0t I31000x21000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 16000/N2  then rows R1:10000 N1:15000 N2:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 16000/S 0/ 0/  then rows R1:10000 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 41000/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 41000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecB_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000 S:41000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000 S:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows N1:20000 N2:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 90000/S  then rows N1:20000 S:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 90000/S 0/N2  then rows N1:20000 S:90000 N2:100000  log I20000x0t I100000x90000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows R1:10000 N1:15000 R2:20000 R3:30000 N2:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 90000/S 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 90000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_SecL_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000 S:90000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_Empty_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_Empty_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 21000/N2  then rows N2:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_Empty_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 21000/S  then rows S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_Empty_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 21000/S 0/N2  then rows S:21000 N2:31000  log I20000x0t I31000x21000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_Btw_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_Btw_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 16000/N2  then rows R1:10000 N2:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_Btw_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 16000/S 0/ 0/  then rows R1:10000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_Btw_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 S:16000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_End_Close()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_End_New()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 41000/N2  then rows R1:10000 R2:20000 R3:30000 N2:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_End_Walk()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 41000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_L_FSec_End_PrevNew()
    var
        P: TestPage "ASN Oi List";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 S:41000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:20000 N2:30000  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:13332 N1:20000  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:15000 N2:17500 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:50000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_T_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_F_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:20000 N2:30000  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:13332 N1:20000  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:15000 N2:17500 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:50000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FIns_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:17000 N2:27000  log I20000x0t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:11332 N1:17000  log I20000x0t I11332x17000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 N2:18500 R2:20000 R3:30000  log I15000x10000t I18500x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 17000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:13500 N1:17000 R2:20000 R3:30000  log I15000x10000t I13500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 R2:20000 N2:27000 R3:30000  log I40000x30000t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 17000/N1 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K17_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:25000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:25000 N2:35000  log I20000x0t I35000x25000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:25000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:16666 N1:25000  log I20000x0t I16666x25000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then The line cannot be split. log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 25000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:17500 R2:20000 N1:25000 R3:30000  log I15000x10000t I17500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 N1:25000 R3:30000 N2:35000  log I40000x30000t I35000x25000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 25000/N1 0/ 0/  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_K25_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:17000 N2:27000  log I20000x0t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:11332 N1:17000  log I20000x0t I11332x17000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 N2:18500 R2:20000 R3:30000  log I15000x10000t I18500x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 17000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:13500 N1:17000 R2:20000 R3:30000  log I15000x10000t I13500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 R2:20000 N2:27000 R3:30000  log I40000x30000t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 17000/N1 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FK17_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows S:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 19000/N2  then rows N2:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 19000/S  then rows S:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 19000/S 0/N2  then rows S:19000 N1:20000 N2:29000  log I20000x0t I29000x19000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 14000/N2  then rows R1:10000 N2:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 14000/S 0/ 0/  then rows R1:10000 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 S:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 39000/N2  then rows R1:10000 R2:20000 R3:30000 N2:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 39000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 S:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecA_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 S:39000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000 S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 21000/N2  then rows N1:20000 N2:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 21000/S  then rows N1:20000 S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 21000/S 0/N2  then rows N1:20000 S:21000 N2:31000  log I20000x0t I31000x21000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 16000/N2  then rows R1:10000 N1:15000 N2:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 16000/S 0/ 0/  then rows R1:10000 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 41000/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 41000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecB_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000 S:41000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000 S:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows N1:20000 N2:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 90000/S  then rows N1:20000 S:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 90000/S 0/N2  then rows N1:20000 S:90000 N2:100000  log I20000x0t I100000x90000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows R1:10000 N1:15000 R2:20000 R3:30000 N2:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 90000/S 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 90000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_SecL_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000 S:90000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_Empty_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_Empty_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 21000/N2  then rows N2:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_Empty_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 21000/S  then rows S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 21000/S 0/N2  then rows S:21000 N2:31000  log I20000x0t I31000x21000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_Btw_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_Btw_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 16000/N2  then rows R1:10000 N2:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_Btw_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 16000/S 0/ 0/  then rows R1:10000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 S:16000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_End_Close()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_End_New()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 41000/N2  then rows R1:10000 R2:20000 R3:30000 N2:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_End_Walk()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 41000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_P_FSec_End_PrevNew()
    var
        P: TestPage "ASN Oi Card";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('H', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Previous() then
                At += 'prev ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 S:41000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:20000 N2:30000  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'T');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:13332 N1:20000  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:15000 N2:17500 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:50000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_T_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'T');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'F');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_F_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'F');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:20000 N2:30000  log I20000x0t I30000x20000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:13332 N1:20000  log I20000x0t I13332x20000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:15000 N2:17500 R2:20000 R3:30000  log I15000x10000t I17500x15000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:50000  log I40000x30000t I50000x40000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FIns_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FIns');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:17000 N2:27000  log I20000x0t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:11332 N1:17000  log I20000x0t I11332x17000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 N2:18500 R2:20000 R3:30000  log I15000x10000t I18500x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 17000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:13500 N1:17000 R2:20000 R3:30000  log I15000x10000t I13500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 R2:20000 N2:27000 R3:30000  log I40000x30000t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 17000/N1 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K17_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:25000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:25000 N2:35000  log I20000x0t I35000x25000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:25000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'K25');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:16666 N1:25000  log I20000x0t I16666x25000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then The line cannot be split. log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 25000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:17500 R2:20000 N1:25000 R3:30000  log I15000x10000t I17500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 R2:20000 N1:25000 R3:30000 N2:35000  log I40000x30000t I35000x25000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 25000/N1 0/ 0/  then rows R1:10000 R2:20000 N1:25000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_K25_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'K25');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows N1:17000 N2:27000  log I20000x0t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/  then rows N1:17000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 0/ 0/N2  then rows N2:11332 N1:17000  log I20000x0t I11332x17000f',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 N2:18500 R2:20000 R3:30000  log I15000x10000t I18500x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 17000/N1 20000/R2 30000/R3 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:13500 N1:17000 R2:20000 R3:30000  log I15000x10000t I13500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 0/N2  then rows R1:10000 N1:17000 R2:20000 N2:27000 R3:30000  log I40000x30000t I27000x17000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 17000/N1 0/ 0/  then rows R1:10000 N1:17000 R2:20000 R3:30000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FK17_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FK17');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3  then The line cannot be split. log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows S:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 19000/N2  then rows N2:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 19000/S  then rows S:19000 N1:20000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 19000/S 0/N2  then rows S:19000 N1:20000 N2:29000  log I20000x0t I29000x19000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 14000/N2  then rows R1:10000 N2:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 14000/S 0/ 0/  then rows R1:10000 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 S:14000 N1:15000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 S:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 39000/N2  then rows R1:10000 R2:20000 R3:30000 N2:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 39000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 S:39000 N1:40000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecA_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecA');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 S:39000 N1:40000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000 S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 21000/N2  then rows N1:20000 N2:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 21000/S  then rows N1:20000 S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 21000/S 0/N2  then rows N1:20000 S:21000 N2:31000  log I20000x0t I31000x21000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 16000/N2  then rows R1:10000 N1:15000 N2:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 16000/S 0/ 0/  then rows R1:10000 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 S:16000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 41000/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 41000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecB_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecB');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000 S:41000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows N1:20000 S:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows N1:20000 N2:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 90000/S  then rows N1:20000 S:90000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 90000/S 0/N2  then rows N1:20000 S:90000 N2:100000  log I20000x0t I100000x90000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows R1:10000 N1:15000 R2:20000 R3:30000 N2:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 90000/S 0/ 0/  then rows R1:10000 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 N1:15000 R2:20000 R3:30000 S:90000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 90000/N2  then rows R1:10000 R2:20000 R3:30000 N1:40000 N2:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 90000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 N1:40000 S:90000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_SecL_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'SecL');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 N1:40000 S:90000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_Empty_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_Empty_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 21000/N2  then rows N2:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_Empty_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 21000/S  then rows S:21000  log I20000x0t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_Empty_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 0, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 21000/S 0/N2  then rows S:21000 N2:31000  log I20000x0t I31000x21000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_Btw_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_Btw_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 16000/N2  then rows R1:10000 N2:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_Btw_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 15000/N1 20000/R2 30000/R3 16000/S 0/ 0/  then rows R1:10000 S:16000 R2:20000 R3:30000  log I15000x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_Btw_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 10000/R1 0/N2  then rows R1:10000 N2:12500 S:16000 R2:20000 R3:30000  log I15000x10000t I12500x10000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_End_Close()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1  then rows R1:10000 R2:20000 R3:30000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_End_New()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 0/ 41000/N2  then rows R1:10000 R2:20000 R3:30000 N2:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_End_Walk()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 10000/R1 20000/R2 30000/R3 40000/N1 41000/S 0/ 0/  then rows R1:10000 R2:20000 R3:30000 S:41000  log I40000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure OI_W_FSec_End_PrevNew()
    var
        P: TestPage "ASN Oi Work";
        At: Text;
        I: Integer;
    begin
        Hook.Seed('', 3, 'FSec');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Previous() then
                At += 'prev ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/N1 prev 30000/R3 0/N2  then rows R1:10000 R2:20000 R3:30000 N2:35000 S:41000  log I40000x30000t I35000x30000t',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;

    var
        Hook: Codeunit "ASN Oi Hook";
}
