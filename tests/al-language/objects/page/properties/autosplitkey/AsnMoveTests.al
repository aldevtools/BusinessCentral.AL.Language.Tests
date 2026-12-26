// Each expected text is BC 28.5's own answer.
codeunit 95401 "ASN R3 Tests A"
{
    Subtype = Test;

    [Test]
    procedure H1_L_Btw_Non_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Non_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Non_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Non_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Non_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Non_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Non_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Non_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Non_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Get3_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_First_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Last_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_Next_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNon_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UGet3_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UFirst_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_ULast_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_Btw_UNext_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Non_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Get3_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    var
        Hook: Codeunit "ASN R3 Hook";

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 95402 "ASN R3 Tests B"
{
    Subtype = Test;

    [Test]
    procedure H1_L_End_Get3_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Get3_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Get3_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Get3_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Get3_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Get3_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Get3_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Get3_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_First_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Last_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_Next_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNon_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UGet3_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UFirst_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_ULast_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_Next()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_Prev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_First()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_Last()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_Key()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_Rec()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_FFirst()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindFirstField(P.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_FNext()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindNextField(P.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_L_End_UNext_FPrev()
    var
        P: TestPage "ASN R3A List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.DoIt.Invoke();
            if P.FindPreviousField(P.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N1');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Non_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Get3_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_First_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_First_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    var
        Hook: Codeunit "ASN R3 Hook";

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 95403 "ASN R3 Tests C"
{
    Subtype = Test;

    [Test]
    procedure H1_C_Btw_First_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_First_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_First_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_First_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_First_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_First_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_First_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Last_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_Next_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNon_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UGet3_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UFirst_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_ULast_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_Btw_UNext_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Non_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Get3_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_First_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Last_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Last_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Last_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    var
        Hook: Codeunit "ASN R3 Hook";

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 95404 "ASN R3 Tests D"
{
    Subtype = Test;

    [Test]
    procedure H1_C_End_Last_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Last_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Last_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Last_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Last_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Last_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_Next_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNon_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UGet3_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UFirst_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_ULast_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_Next()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_Prev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_First()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_Last()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_Key()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_Rec()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_FFirst()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_FNext()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_C_End_UNext_FPrev()
    var
        P: TestPage "ASN R3A Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Non_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Get3_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_First_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Last_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Next_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Next_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Next_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Next_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    var
        Hook: Codeunit "ASN R3 Hook";

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 95405 "ASN R3 Tests E"
{
    Subtype = Test;

    [Test]
    procedure H1_D_Btw_Next_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Next_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Next_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Next_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_Next_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNon_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UGet3_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UFirst_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_ULast_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_Btw_UNext_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Non_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Non');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Get3_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Get3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_First_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'First');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Last_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Last');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_Next_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'Next');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNon_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNon_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNon_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNon_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNon_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    var
        Hook: Codeunit "ASN R3 Hook";

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 95406 "ASN R3 Tests F"
{
    Subtype = Test;

    [Test]
    procedure H1_D_End_UNon_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNon_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNon_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNon_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNon');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to0',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UGet3_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UGet3');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to30000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UFirst_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UFirst');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:70000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_ULast_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'ULast');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to50000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_Next()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_Prev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_First()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_Last()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_Key()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.GoToKey(Head, 10000) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_Rec()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            Row.Get(Head, 10000);
            if P.Lines.GoToRecord(Row) then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_FFirst()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindFirstField(P.Lines.Tag, 'R3') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 30000/R3 0/N1  then rows R1:10000 R3:30000 N1:40000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_FNext()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindNextField(P.Lines.Tag, 'R5') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 50000/R5 0/N1  then rows R1:10000 R3:30000 R5:50000 N1:60000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H1_D_End_UNext_FPrev()
    var
        P: TestPage "ASN R3A Doc";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.Seed(Head, 3, 'UNext');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.DoIt.Invoke();
            if P.Lines.FindPreviousField(P.Lines.Tag, 'R1') then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=n 10000/R1 0/N1  then rows R1:10000 N1:20000 R3:30000 R5:50000  log A0to10000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_None_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_None_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_None_Next()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_None_Last()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_None_Key()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            if P.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_None_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_None_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Typed_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Typed_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Typed_Next()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Typed_Last()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Typed_Key()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Typed_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Typed_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Mod_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Mod_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Mod_Next()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Mod_Last()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Mod_Key()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Mod_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModA');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Mod_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModA');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Ren_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('RenA');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows N1:15000 R2:20000 R3:30000 R1:11000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Ren_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('RenA');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows N1:15000 R2:20000 R3:30000 R1:11000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Ren_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('RenA');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows N1:15000 R2:20000 R3:30000 R1:11000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Ren_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('RenA');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows N1:15000 R2:20000 R3:30000 R1:11000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Del_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('DelA');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Del_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('DelA');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Del_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('DelA');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Btw_Del_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('DelA');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows N1:15000 R2:20000 R3:30000  log I15000x10000t{,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_None_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_None_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_None_Next()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_None_Last()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_None_Key()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            if P.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_None_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_None_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Typed_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Typed_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Typed_Next()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Typed_Last()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Typed_Key()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            if P.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Typed_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Typed_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.Other.SetValue('typed');
            P.New();
            P.Tag.SetValue('N1');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Mod_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Mod_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Mod_Next()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Mod_Last()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Mod_Key()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Mod_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModE');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Mod_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('ModE');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Ren_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('RenE');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 N1:40000 R3:31000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Ren_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('RenE');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 N1:40000 R3:31000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Ren_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('RenE');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 N1:40000 R3:31000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Ren_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('RenE');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 N1:40000 R3:31000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Del_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('DelE');
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Del_Prev()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('DelE');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Del_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('DelE');
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_End_Del_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            Hook.Change('DelE');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 N1:40000  log I40000x30000t{,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_None_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 n  then rows N2:13332 N1:20000  log I20000x0t{,,} I13332x20000f{,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_Typed_First()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('typed');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 n  then rows N2:13332 N1:20000TYPED  log I20000x0t{,,} I13332x20000f{,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    var
        Hook: Codeunit "ASN R3 Hook";

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 95407 "ASN R3 Tests G"
{
    Subtype = Test;

    [Test]
    procedure H2_L_Above_None_Next()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 y  then rows N2:13332 N1:20000  log I20000x0t{,,} I13332x20000f{,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_Typed_Next()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('typed');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 y  then rows N2:13332 N1:20000TYPED  log I20000x0t{,,} I13332x20000f{,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_None_Last()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 y  then rows N2:13332 N1:20000  log I20000x0t{,,} I13332x20000f{,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_Typed_Last()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('typed');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            if P.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 y  then rows N2:13332 N1:20000TYPED  log I20000x0t{,,} I13332x20000f{,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_None_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 0/  then rows N2:13332 N1:20000  log I20000x0t{,,} I13332x20000f{,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_Typed_New()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('typed');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 0/  then rows N2:13332 N1:20000TYPED  log I20000x0t{,,} I13332x20000f{,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_None_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2  then rows N2:13332 N1:20000  log I20000x0t{,,} I13332x20000f{,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_L_Above_Typed_Close()
    var
        P: TestPage "ASN R3I List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('typed');
            if P.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2  then rows N2:13332 N1:20000TYPED  log I20000x0t{,,} I13332x20000f{,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_None_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_None_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_None_Next()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_None_Last()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_None_Key()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_None_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_None_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Typed_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Typed_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Typed_Next()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Typed_Last()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Typed_Key()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Typed_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Typed_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000TYPED N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Mod_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Mod_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Mod_Next()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Mod_Last()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Mod_Key()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModA');
            if P.Lines.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Mod_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModA');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Mod_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModA');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000MOD N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Ren_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('RenA');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:11000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Ren_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('RenA');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:11000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Ren_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('RenA');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:11000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Ren_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('RenA');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:11000 N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Del_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('DelA');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Del_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('DelA');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Del_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('DelA');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Btw_Del_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('DelA');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows N1:15000 R2:20000 R3:30000  log I15000x10000t{H,R1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_None_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_None_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_None_Next()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_None_Last()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_None_Key()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_None_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_None_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 R3:30000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Typed_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{H,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Typed_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{H,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Typed_Next()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{H,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Typed_Last()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{H,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Typed_Key()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{H,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Typed_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{H,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Typed_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.Other.SetValue('typed');
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 R3:30000TYPED N1:40000  log I40000x30000t{H,R3,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Mod_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Mod_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Mod_Next()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Mod_Last()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Mod_Key()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModE');
            if P.Lines.GoToKey(Head, 20000) then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Mod_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModE');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Mod_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('ModE');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 R3:30000MOD N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Ren_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('RenE');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:31000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Ren_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('RenE');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 R3:31000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Ren_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('RenE');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 R3:31000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Ren_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('RenE');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 R3:31000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Del_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('DelE');
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Del_Prev()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('DelE');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y  then rows R1:10000 R2:20000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Del_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('DelE');
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=0/  then rows R1:10000 R2:20000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_End_Del_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedOnInsert(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            Hook.Change('DelE');
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at= then rows R1:10000 R2:20000 N1:40000  log I40000x30000t{H,R3,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_None_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 n  then rows N2:13332 N1:20000  log I20000x0t{H,,} I13332x20000f{H,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_Typed_First()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('typed');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.First() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 n  then rows N2:13332 N1:20000TYPED  log I20000x0t{H,,} I13332x20000f{H,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_None_Next()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 y  then rows N2:13332 N1:20000  log I20000x0t{H,,} I13332x20000f{H,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_Typed_Next()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('typed');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Next() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 y  then rows N2:13332 N1:20000TYPED  log I20000x0t{H,,} I13332x20000f{H,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_None_Last()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 y  then rows N2:13332 N1:20000  log I20000x0t{H,,} I13332x20000f{H,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_Typed_Last()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('typed');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            if P.Lines.Last() then
                At += 'y '
            else
                At += 'n ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 y  then rows N2:13332 N1:20000TYPED  log I20000x0t{H,,} I13332x20000f{H,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_None_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 0/  then rows N2:13332 N1:20000  log I20000x0t{H,,} I13332x20000f{H,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_Typed_New()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('typed');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2 0/  then rows N2:13332 N1:20000TYPED  log I20000x0t{H,,} I13332x20000f{H,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_None_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2  then rows N2:13332 N1:20000  log I20000x0t{H,,} I13332x20000f{H,N1,}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H2_C_Above_Typed_Close()
    var
        P: TestPage "ASN R3I Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedEmpty(Head);
        P.OpenEdit();
        asserterror begin
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('typed');
            if P.Lines.Previous() then
                At += 'y '
            else
                At += 'n ';
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Close();
            Error('rows %1', Hook.Rows());
        end;
        Same('at=y 0/ 0/N2  then rows N2:13332 N1:20000TYPED  log I20000x0t{H,,} I13332x20000f{H,N1,TYPED}',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_N_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IN');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_N_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IN');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_Sm_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'ISm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_Sm_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'ISm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_St_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'ISt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_St_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'ISt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 90000/N2 | 30000/B 20000/A 10000/C 25000/N1 90000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:90000  log V0 I25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_Dm_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IDm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_Dm_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IDm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_Dt_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IDt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_I_Dt_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IDt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_N_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MN');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_N_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MN');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_Sm_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MSm');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_Sm_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MSm');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 25000/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000 M25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_St_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MSt');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_St_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MSt');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 90000/N2 | 30000/B 20000/A 10000/C 25000/N1 90000/N2 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:90000  log V0 I25000 M25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_Dm_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MDm');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_Dm_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MDm');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 N1:25000O B:30000 N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_Dt_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MDt');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_M_Dt_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MDt');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000O N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_N_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VN');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_N_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VN');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_Sm_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VSm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_Sm_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VSm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 22500/N1 32500/N2 0/  then rows C:10000 A:20000 N1:22500 S:25000 B:30000 N2:32500  log V0 I22500 V0 I32500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    var
        Hook: Codeunit "ASN R3 Hook";

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;
}

codeunit 95408 "ASN R3 Tests H"
{
    Subtype = Test;

    [Test]
    procedure H3_D_L_V_St_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VSt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_St_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VSt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000 S:90000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_Dm_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VDm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_Dm_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VDm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 10000/C 20000/N1 40000/N2 0/  then rows C:10000 N1:20000 B:30000 N2:40000  log V0 I20000 V0 I40000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_Dt_Top()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VDt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_L_V_Dt_End()
    var
        P: TestPage "ASN R3TD List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VDt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 10000/C 30000/N1 40000/N2 0/  then rows C:10000 A:20000 N1:30000 N2:40000  log V0 I30000 V0 I40000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_N_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IN');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_N_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IN');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_Sm_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'ISm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_Sm_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'ISm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_St_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'ISt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_St_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'ISt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 90000/N2 | 30000/B 20000/A 10000/C 25000/N1 90000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:90000  log V0 I25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_Dm_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IDm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_Dm_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IDm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_Dt_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IDt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_I_Dt_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IDt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_N_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MN');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_N_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MN');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_Sm_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MSm');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_Sm_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MSm');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 25000/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000 M25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_St_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MSt');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_St_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MSt');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 90000/N2 | 30000/B 20000/A 10000/C 25000/N1 90000/N2 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:90000  log V0 I25000 M25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_Dm_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MDm');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_Dm_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MDm');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 N1:25000O B:30000 N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_Dt_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MDt');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_M_Dt_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MDt');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000O N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_N_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VN');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_N_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VN');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_Sm_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VSm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_Sm_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VSm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 22500/N1 32500/N2 0/  then rows C:10000 A:20000 N1:22500 S:25000 B:30000 N2:32500  log V0 I22500 V0 I32500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_St_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VSt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_St_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VSt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000 S:90000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_Dm_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VDm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_Dm_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VDm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 10000/C 20000/N1 40000/N2 0/  then rows C:10000 N1:20000 B:30000 N2:40000  log V0 I20000 V0 I40000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_Dt_Top()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VDt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at= then The line cannot be split. log',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_D_C_V_Dt_End()
    var
        P: TestPage "ASN R3TD Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VDt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 10000/C 30000/N1 40000/N2 0/  then rows C:10000 A:20000 N1:30000 N2:40000  log V0 I30000 V0 I40000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_N_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IN');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 N1:25000 N2:27500 B:30000  log V0 I25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_N_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IN');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_Sm_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'ISm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_Sm_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'ISm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_St_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'ISt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 90000/N2 | 20000/A 25000/N1 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:90000  log V0 I25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_St_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'ISt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 90000/N2 | 20000/A 30000/B 10000/C 25000/N1 90000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:90000  log V0 I25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_Dm_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IDm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 N1:25000 N2:27500 B:30000  log V0 I25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_Dm_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IDm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_I_Dt_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'IDt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_N_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MN');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 20000/A 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 N1:25000O N2:27500 B:30000  log V0 I25000 M25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_N_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MN');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_Sm_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MSm');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 25000/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000 M25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_Sm_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MSm');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 25000/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000 M25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_St_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MSt');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 90000/N2 | 20000/A 25000/N1 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:90000  log V0 I25000 M25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_St_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MSt');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 90000/N2 | 20000/A 30000/B 10000/C 25000/N1 90000/N2 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:90000  log V0 I25000 M25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_Dm_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MDm');
        P.OpenEdit();
        asserterror begin
            P.First();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 N1:25000O N2:27500 B:30000  log V0 I25000 M25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_Dm_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MDm');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 N1:25000O B:30000 N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_M_Dt_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'MDt');
        P.OpenEdit();
        asserterror begin
            P.Last();
            P.New();
            P.Tag.SetValue('N1');
            P.Other.SetValue('o');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.New();
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            P.Tag.SetValue('N2');
            At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000O N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_N_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VN');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 N1:25000 N2:27500 B:30000  log V0 I25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_N_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VN');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_Sm_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VSm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 27500/N1 28750/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 S:25000 N1:27500 N2:28750 B:30000  log V0 I27500 V0 I28750',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_Sm_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VSm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 22500/N1 32500/N2 0/  then rows C:10000 A:20000 N1:22500 S:25000 B:30000 N2:32500  log V0 I22500 V0 I32500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_St_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VSt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 N1:25000 N2:27500 B:30000 S:90000  log V0 I25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_St_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VSt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000 S:90000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_Dm_Top()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VDm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/N1 25000/N2 30000/B 10000/C 0/  then rows C:10000 N1:20000 N2:25000 B:30000  log V0 I20000 V0 I25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_Dm_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VDm');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 10000/C 20000/N1 40000/N2 0/  then rows C:10000 N1:20000 B:30000 N2:40000  log V0 I20000 V0 I40000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_L_V_Dt_End()
    var
        P: TestPage "ASN R3TK List";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := '';
        Hook.SeedT(Head, 'VDt');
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
            At += '| ';
            if P.First() then
                repeat
                    At += Hook.Num(P."Line No.".AsInteger()) + '/' + P.Tag.Value + ' ';
                    I += 1;
                until (not P.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 10000/C 30000/N1 40000/N2 0/  then rows C:10000 A:20000 N1:30000 N2:40000  log V0 I30000 V0 I40000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_N_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IN');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 N1:25000 N2:27500 B:30000  log V0 I25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_N_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IN');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_Sm_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'ISm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_Sm_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'ISm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_St_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'ISt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 90000/N2 | 20000/A 25000/N1 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:90000  log V0 I25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_St_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'ISt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 90000/N2 | 20000/A 30000/B 10000/C 25000/N1 90000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:90000  log V0 I25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_Dm_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IDm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 N1:25000 N2:27500 B:30000  log V0 I25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_Dm_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IDm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_I_Dt_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'IDt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_N_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MN');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 20000/A 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 N1:25000O N2:27500 B:30000  log V0 I25000 M25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_N_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MN');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_Sm_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MSm');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 25000/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000 M25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_Sm_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MSm');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 25000/N1  then Validation error for Field: Tag,  Message = ''This field cannot be validated since the key fields are not valid.'' log V0 I25000 M25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_St_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MSt');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 90000/N2 | 20000/A 25000/N1 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:90000  log V0 I25000 M25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_St_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MSt');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 90000/N2 | 20000/A 30000/B 10000/C 25000/N1 90000/N2 0/  then rows C:10000 A:20000 N1:25000O B:30000 N2:90000  log V0 I25000 M25000 V90000 M90000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_Dm_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MDm');
        P.OpenEdit();
        asserterror begin
            P.Lines.First();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 N1:25000O N2:27500 B:30000  log V0 I25000 M25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_Dm_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MDm');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 N1:25000O B:30000 N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_M_Dt_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'MDt');
        P.OpenEdit();
        asserterror begin
            P.Lines.Last();
            P.Lines.New();
            P.Lines.Tag.SetValue('N1');
            P.Lines.Other.SetValue('o');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.New();
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            P.Lines.Tag.SetValue('N2');
            At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=25000/N1 0/ 0/N2 | 20000/A 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000O N2:35000  log V0 I25000 M25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_V_N_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VN');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 N1:25000 N2:27500 B:30000  log V0 I25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_V_N_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VN');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_V_Sm_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VSm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 27500/N1 28750/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 S:25000 N1:27500 N2:28750 B:30000  log V0 I27500 V0 I28750',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_V_Sm_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VSm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 22500/N1 32500/N2 0/  then rows C:10000 A:20000 N1:22500 S:25000 B:30000 N2:32500  log V0 I22500 V0 I32500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_V_St_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VSt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 25000/N1 27500/N2 30000/B 10000/C 0/  then rows C:10000 A:20000 N1:25000 N2:27500 B:30000 S:90000  log V0 I25000 V0 I27500',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_V_St_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VSt');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/A 30000/B 10000/C 25000/N1 35000/N2 0/  then rows C:10000 A:20000 N1:25000 B:30000 N2:35000 S:90000  log V0 I25000 V0 I35000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_V_Dm_Top()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VDm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 20000/N1 25000/N2 30000/B 10000/C 0/  then rows C:10000 N1:20000 N2:25000 B:30000  log V0 I20000 V0 I25000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    [Test]
    procedure H3_K_C_V_Dm_End()
    var
        P: TestPage "ASN R3TK Card";
        Row: Record "ASN R3 Row";
        At: Text;
        I: Integer;
        Head: Code[10];
    begin
        Head := 'H';
        Hook.SeedT(Head, 'VDm');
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
            At += '| ';
            if P.Lines.First() then
                repeat
                    At += Hook.Num(P.Lines."Line No.".AsInteger()) + '/' + P.Lines.Tag.Value + ' ';
                    I += 1;
                until (not P.Lines.Next()) or (I > 12);
            P.Close();
            Error('rows %1', Hook.TRows());
        end;
        Same('at=0/N1 0/ 0/N2 | 30000/B 10000/C 20000/N1 40000/N2 0/  then rows C:10000 N1:20000 B:30000 N2:40000  log V0 I20000 V0 I40000',
            StrSubstNo('at=%1 then %2 log%3', At, GetLastErrorText(), Hook.Log()));
    end;

    var
        Hook: Codeunit "ASN R3 Hook";

    local procedure Same(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('BC gives <%1>, got <%2>', Expected, Actual);
    end;
}
