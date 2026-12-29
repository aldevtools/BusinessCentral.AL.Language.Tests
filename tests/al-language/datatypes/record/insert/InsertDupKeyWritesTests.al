// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert--method
// Probe (al-runner 10948): xRec writes in Delete, and Rec.Insert(false) in a table extension OnInsert.
// BC versions: 27, 28, 29

codeunit 64946 "LT DKM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Go(Setup: Integer; Site: Text; Act: Integer; RFirst: Boolean; Bc: Text)
    var
        T: Record "LT DKM Row";
        P: Record "LT DKM Plain";
        Mode: Codeunit "LT DKM Mode";
        Log: Codeunit "LT DKM Log";
        Worker: Codeunit "LT DKM Worker";
        Ok: Boolean;
        I: Integer;
        Out: Text;
        Observer: Codeunit "Probe Observer";
    begin
        T.DeleteAll(false);
        P.DeleteAll(false);
        for I := 1 to 4 do begin
            T.K := 'K' + Format(I);
            T.A := 'a' + Format(I);
            T.B := 'b' + Format(I);
            T.C := 'c' + Format(I);
            T.Insert(false);
            P.TransferFields(T);
            P.Insert(false);
        end;
        Log.Reset();
        Mode.Arm(Setup, Site, Act, RFirst);
        Commit();
        ClearLastError();
        if Setup in [5, 6] then
            Ok := Rows(Setup)
        else
            Ok := Worker.Run();
        Out := Format(Ok) + '|' + GetLastErrorCode() + '|' + CopyStr(GetLastErrorText(), 1, 120) + '|' + Log.All() + '|rows ';
        T.Reset();
        if T.FindSet() then
            repeat
                Out += T.K + '/' + T.A + '/' + T.B + '/' + T.C + ';';
            until T.Next() = 0;
        Out += '|plain ';
        if P.FindSet() then
            repeat
                Out += P.K + '/' + P.A + '/' + P.B + ';';
            until P.Next() = 0;
        Observer.Observe('cell', Out);
        Observer.Expect('cell', Bc);
        Observer.Verify();
    end;

    local procedure Rows(Setup: Integer): Boolean
    var
        R: Record "LT DKM Row";
        Log: Codeunit "LT DKM Log";
    begin
        if Setup = 5 then
            R.SetRange(K, 'K1')
        else
            R.SetRange(K, 'K1', 'K3');
        R.DeleteAll(true);
        Log.Site('ret r=' + R.K + '/' + R.A + '/' + R.B);
        exit(true);
    end;

    [Test]
    procedure M_S1_EBD_13()
    begin
        Go(1, 'E.BD', 13, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/M r=K1/a1/M;T.D x=K1/a1/M r=K1/a1/M;E.D x=K1/a1/M r=K1/a1/M;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S1_EBD_14()
    begin
        Go(1, 'E.BD', 14, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/N r=K1/a1/N;T.D x=K1/a1/N r=K1/a1/N;E.D x=K1/a1/N r=K1/a1/N;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S1_TD_13()
    begin
        Go(1, 'T.D', 13, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/M r=K1/a1/b1;E.D x=K1/a1/M r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S1_TD_14()
    begin
        Go(1, 'T.D', 14, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S1_ED_13()
    begin
        Go(1, 'E.D', 13, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/M r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S1_ED_14()
    begin
        Go(1, 'E.D', 14, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S1_EAD_13()
    begin
        Go(1, 'E.AD', 13, false, 'No|DB:RecordNotFound|The LT DKM Row does not exist. Identification fields and values: K=''K1''|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S1_EAD_14()
    begin
        Go(1, 'E.AD', 14, false, 'No|DB:RecordNotFound|The LT DKM Row does not exist. Identification fields and values: K=''K1''|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S2_EBD_13()
    begin
        Go(2, 'E.BD', 13, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/M r=K1/a1/b1;T.D x=K1/a1/M r=K1/a1/b1;E.D x=K1/a1/M r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S2_EBD_14()
    begin
        Go(2, 'E.BD', 14, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S2_TD_13()
    begin
        Go(2, 'T.D', 13, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/M r=K1/a1/b1;E.D x=K1/a1/M r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S2_TD_14()
    begin
        Go(2, 'T.D', 14, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S2_ED_13()
    begin
        Go(2, 'E.D', 13, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/M r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S2_ED_14()
    begin
        Go(2, 'E.D', 14, false, 'No|DB:RecordChanged|The changes to the LT DKM Row record cannot be saved because some information on the page is not up-to-date. Close the p|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S2_EAD_13()
    begin
        Go(2, 'E.AD', 13, false, 'No|DB:RecordNotFound|The LT DKM Row does not exist. Identification fields and values: K=''K1''|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;

    [Test]
    procedure M_S2_EAD_14()
    begin
        Go(2, 'E.AD', 14, false, 'No|DB:RecordNotFound|The LT DKM Row does not exist. Identification fields and values: K=''K1''|E.BD x=K1/a1/b1 r=K1/a1/b1;T.D x=K1/a1/b1 r=K1/a1/b1;E.D x=K1/a1/b1 r=K1/a1/b1;|rows K1/a1/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;K4/a4/b4/c4;|plain K1/a1/b1;K2/a2/b2;K3/a3/b3;K4/a4/b4;');
    end;
}
