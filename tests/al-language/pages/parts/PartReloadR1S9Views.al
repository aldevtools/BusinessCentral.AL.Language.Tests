// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. Part SourceTableView descending; SubPageLink const and filter.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001); the LT PRR objects of PartReloadR1Fixtures.al
// Probe: al-runner pull request 11052 review, round 1 (host field validate writes the rows of one ListPart; part of 11038). Host: Card with one ListPart "Lines" linked on
//   the host field "Link No." (heads H1 H2 H3, filter H2|H3 on the host). Rows of H2: B01..Bn, Group Code OLD2, Qty = row number; H1: A01; H3: X01 X02; N1 (no head row): N01 N02.
//   Host fields: Plain (no validate), Cmd and "Cmd Sub" (validate runs the command of "LT PRR Ops": NONE reads, MODALL, MOD:<book>, INS:<book>, DEL:<book>, REN:<book>, DELALL,
//   DELFLT:<filter>, DET, RELINK*, CC:<MODALL|INS|SAME>), page variables PgPlain, PgPartUpd (CurrPage.Lines.Page.Update(false) after), PgUpdBefore / PgUpdAfter (CurrPage.Update(false)).
//   Trace of the part: o OnOpenPage, r<book> OnAfterGetRecord, c<book> OnAfterGetCurrRecord; a long trace is cut to its first four and last four entries plus counts.
//   Steps are numbered; rd = the part's current row (Book/Group Code/Qty), rows = all rows by First/Next. A trailing //0 row is the empty line after the last row.
// BC versions: 27, 28, 29 by CI (the local observation was identical on all three)

codeunit 65064 "LT PRR S9 Views"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Ops: Codeunit "LT PRR Ops";

    local procedure Initialize(N: Integer; WithDet: Boolean)
    var
        Head: Record "LT PRR Head";
        Line: Record "LT PRR Line";
        Det: Record "LT PRR Detail";
        Co: Record Company;
        I: Integer;
        J: Integer;
        Book: Text;
    begin
        Det.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        Co.SetFilter(Name, '<>%1', CompanyName());
        if Co.FindSet() then
            repeat
                Line.ChangeCompany(Co.Name);
                Line.DeleteAll();
            until Co.Next() = 0;
        AddHead('H1');
        AddHead('H2');
        AddHead('H3');
        AddLine(CompanyName(), 'H1', 'A01', 'OLD1', 1);
        AddLine(CompanyName(), 'H3', 'X01', 'OLD3', 1);
        AddLine(CompanyName(), 'H3', 'X02', 'OLD3', 2);
        AddLine(CompanyName(), 'N1', 'N01', 'OLD4', 1);
        AddLine(CompanyName(), 'N1', 'N02', 'OLD4', 2);
        for I := 1 to N do begin
            Book := 'B' + CopyStr('0' + Format(I), StrLen(Format(I)), 2);
            AddLine(CompanyName(), 'H2', CopyStr(Book, 1, 10), 'OLD2', I);
            if WithDet then
                for J := 1 to I do begin
                    Det.Init();
                    Det."Head No." := 'H2';
                    Det.Book := CopyStr(Book, 1, 10);
                    Det.Seq := J;
                    Det.Insert();
                end;
        end;
        if Ops.OtherCompany() <> '' then
            AddLine(Ops.OtherCompany(), 'H2', 'B01', 'OTHER', 1);
        Commit();
        Log.Reset();
    end;

    local procedure AddHead(No: Code[20])
    var
        Head: Record "LT PRR Head";
    begin
        Head."No." := No;
        Head."Link No." := No;
        Head.Insert();
    end;

    local procedure AddLine(Company: Text; HeadNo: Code[20]; Book: Code[10]; GroupCode: Code[20]; Qty: Integer)
    var
        Line: Record "LT PRR Line";
    begin
        Line.ChangeCompany(Company);
        Line."Head No." := HeadNo;
        Line.Book := Book;
        Line."Group Code" := GroupCode;
        Line.Qty := Qty;
        Line.Insert();
    end;

    local procedure Condense(var L: List of [Text]; News: Integer) Result: Text
    var
        N: Integer;
        T: Text;
    begin
        N := L.Count();
        if N <= 7 then begin
            foreach T in L do
                Result += T + ';';
            exit;
        end;
        Result := 'n=' + Format(N) + ' ' + L.Get(1) + ';' + L.Get(2) + ';' + L.Get(3) + ';..;' + L.Get(N - 1) + ';' + L.Get(N) + '; new=' + Format(News);
    end;

    local procedure Summ(var Line: Record "LT PRR Line") Result: Text
    var
        L: List of [Text];
        News: Integer;
    begin
        if Line.FindSet() then
            repeat
                L.Add(Line."Head No." + ':' + Line.Book + '=' + Line."Group Code");
                if Line."Group Code" = 'NEW' then
                    News += 1;
            until Line.Next() = 0;
        Result := Condense(L, News);
    end;

    local procedure Stored() Result: Text
    var
        Line: Record "LT PRR Line";
        Head: Record "LT PRR Head";
        Links: Text;
    begin
        Result := Summ(Line);
        if Head.FindSet() then
            repeat
                Links += Head."No." + '>' + Head."Link No." + ',';
            until Head.Next() = 0;
        Result += ' | ' + Links;
    end;

    local procedure StoredOther() Result: Text
    var
        Line: Record "LT PRR Line";
    begin
        if Ops.OtherCompany() = '' then
            exit('no other company');
        Line.ChangeCompany(Ops.OtherCompany());
        Result := Summ(Line);
    end;

    local procedure Lg() Result: Text
    var
        Raw: Text;
        Items: List of [Text];
        T: Text;
        N: Integer;
        R: Integer;
        C: Integer;
        I: Integer;
    begin
        Raw := Log.Take();
        if StrLen(Raw) <= 80 then
            exit(Raw);
        Items := Raw.TrimEnd(';').Split(';');
        N := Items.Count();
        foreach T in Items do begin
            if T.StartsWith('r') then
                R += 1;
            if T.StartsWith('c') then
                C += 1;
        end;
        for I := 1 to 4 do
            Result += Items.Get(I) + ';';
        Result += '..;';
        for I := N - 3 to N do
            Result += Items.Get(I) + ';';
        Result += '[n=' + Format(N) + ' r=' + Format(R) + ' c=' + Format(C) + ']';
    end;

    [TryFunction]
    local procedure TryCurD(var Host: TestPage "LT PRR Card Desc"; var R: Text)
    begin
        R := Host.Lines.Book.Value() + '/' + Host.Lines."Group Code".Value() + '/' + Host.Lines.Qty.Value();
    end;

    local procedure CurD(var Host: TestPage "LT PRR Card Desc"): Text
    var
        R: Text;
    begin
        if not TryCurD(Host, R) then begin
            R := 'ERR ' + GetLastErrorText();
            ClearLastError();
        end;
        exit(R);
    end;

    local procedure RowsD(var Host: TestPage "LT PRR Card Desc") Result: Text
    var
        L: List of [Text];
        News: Integer;
    begin
        if Host.Lines.First() then
            repeat
                L.Add(Host.Lines.Book.Value() + '/' + Host.Lines."Group Code".Value() + '/' + Host.Lines.Qty.Value());
                if Host.Lines."Group Code".Value().StartsWith('NEW') then
                    News += 1;
            until not Host.Lines.Next();
        Result := Condense(L, News);
    end;

    [TryFunction]
    local procedure TryCurK(var Host: TestPage "LT PRR Card Const"; var R: Text)
    begin
        R := Host.Lines.Book.Value() + '/' + Host.Lines."Group Code".Value() + '/' + Host.Lines.Qty.Value();
    end;

    local procedure CurK(var Host: TestPage "LT PRR Card Const"): Text
    var
        R: Text;
    begin
        if not TryCurK(Host, R) then begin
            R := 'ERR ' + GetLastErrorText();
            ClearLastError();
        end;
        exit(R);
    end;

    local procedure RowsK(var Host: TestPage "LT PRR Card Const") Result: Text
    var
        L: List of [Text];
        News: Integer;
    begin
        if Host.Lines.First() then
            repeat
                L.Add(Host.Lines.Book.Value() + '/' + Host.Lines."Group Code".Value() + '/' + Host.Lines.Qty.Value());
                if Host.Lines."Group Code".Value().StartsWith('NEW') then
                    News += 1;
            until not Host.Lines.Next();
        Result := Condense(L, News);
    end;

    [TryFunction]
    local procedure TryCurF(var Host: TestPage "LT PRR Card Flt"; var R: Text)
    begin
        R := Host.Lines.Book.Value() + '/' + Host.Lines."Group Code".Value() + '/' + Host.Lines.Qty.Value();
    end;

    local procedure CurF(var Host: TestPage "LT PRR Card Flt"): Text
    var
        R: Text;
    begin
        if not TryCurF(Host, R) then begin
            R := 'ERR ' + GetLastErrorText();
            ClearLastError();
        end;
        exit(R);
    end;

    local procedure RowsF(var Host: TestPage "LT PRR Card Flt") Result: Text
    var
        L: List of [Text];
        News: Integer;
    begin
        if Host.Lines.First() then
            repeat
                L.Add(Host.Lines.Book.Value() + '/' + Host.Lines."Group Code".Value() + '/' + Host.Lines.Qty.Value());
                if Host.Lines."Group Code".Value().StartsWith('NEW') then
                    News += 1;
            until not Host.Lines.Next();
        Result := Condense(L, News);
    end;

    [Test]
    procedure S9_Desc_Z_NoRead()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Plain".SetValue('Z');
        Observer.Observe('1 set Z', Lg());
        Observer.Observe('2 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 set Z', '');
        Observer.Expect('2 rd', 'B01/OLD2/1 | ');
        Observer.Expect('3 rows', 'B04/OLD2/4;B03/OLD2/3;B02/OLD2/2;B01/OLD2/1;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_Z_Read()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        Host."Plain".SetValue('Z');
        Observer.Observe('2 set Z', Lg());
        Observer.Observe('3 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set Z', '');
        Observer.Expect('3 rd', 'B01/OLD2/1 | ');
        Observer.Expect('4 rows', 'B04/OLD2/4;B03/OLD2/3;B02/OLD2/2;B01/OLD2/1;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_MODALL_NoRead()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('1 set MODALL', Lg());
        Observer.Observe('2 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 set MODALL', 'rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('2 rd', 'B01/NEW/1 | ');
        Observer.Expect('3 rows', 'B04/NEW/4;B03/NEW/3;B02/NEW/2;B01/NEW/1;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=4 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_MODALL_Read()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('2 set MODALL', Lg());
        Observer.Observe('3 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set MODALL', 'rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('3 rd', 'B01/NEW/1 | ');
        Observer.Expect('4 rows', 'B04/NEW/4;B03/NEW/3;B02/NEW/2;B01/NEW/1;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=4 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_MODALL_Row2()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        B := Host.Lines.Next();
        Observer.Observe('2 nx', Format(B) + ' ' + CurD(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('3 set MODALL', Lg());
        Observer.Observe('4 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 nx', 'Yes //0 | c;');
        Observer.Expect('3 set MODALL', 'rB01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;c;');
        Observer.Expect('4 rd', '//0 | ');
        Observer.Expect('5 rows', 'B04/NEW/4;B03/NEW/3;B02/NEW/2;B01/NEW/1;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=4 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_MOD_B02_NoRead()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('MOD:B02');
        Observer.Observe('1 set MOD:B02', Lg());
        Observer.Observe('2 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 set MOD:B02', 'rB02;rB02;cB02;');
        Observer.Expect('2 rd', 'B01/OLD2/1 | ');
        Observer.Expect('3 rows', 'B04/OLD2/4;B03/OLD2/3;B02/NEW/2;B01/OLD2/1;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=OLD2;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_MOD_B02_Read()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MOD:B02');
        Observer.Observe('2 set MOD:B02', Lg());
        Observer.Observe('3 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set MOD:B02', 'rB02;rB02;cB02;');
        Observer.Expect('3 rd', 'B01/OLD2/1 | ');
        Observer.Expect('4 rows', 'B04/OLD2/4;B03/OLD2/3;B02/NEW/2;B01/OLD2/1;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=OLD2;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_INS_B99_NoRead()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('INS:B99');
        Observer.Observe('1 set INS:B99', Lg());
        Observer.Observe('2 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 set INS:B99', 'rB99;rB99;cB99;');
        Observer.Expect('2 rd', 'B01/OLD2/1 | ');
        Observer.Expect('3 rows', 'B04/OLD2/4;B03/OLD2/3;B02/OLD2/2;B01/OLD2/1;B99/NEW/99;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;rB99;rB99;cB99;c;');
        Observer.Expect('stored', 'n=10 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_INS_B99_Read()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('INS:B99');
        Observer.Observe('2 set INS:B99', Lg());
        Observer.Observe('3 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set INS:B99', 'rB99;rB99;cB99;');
        Observer.Expect('3 rd', 'B01/OLD2/1 | ');
        Observer.Expect('4 rows', 'B04/OLD2/4;B03/OLD2/3;B02/OLD2/2;B01/OLD2/1;B99/NEW/99;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;rB99;rB99;cB99;c;');
        Observer.Expect('stored', 'n=10 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_DEL_B04_NoRead()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('DEL:B04');
        Observer.Observe('1 set DEL:B04', Lg());
        Observer.Observe('2 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 set DEL:B04', '');
        Observer.Expect('2 rd', 'B01/OLD2/1 | ');
        Observer.Expect('3 rows', 'B03/OLD2/3;B02/OLD2/2;B01/OLD2/1;//0; | rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_DEL_B04_Read()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('DEL:B04');
        Observer.Observe('2 set DEL:B04', Lg());
        Observer.Observe('3 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set DEL:B04', '');
        Observer.Expect('3 rd', 'B01/OLD2/1 | ');
        Observer.Expect('4 rows', 'B03/OLD2/3;B02/OLD2/2;B01/OLD2/1;//0; | rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_DEL_B04_Row2()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        B := Host.Lines.Next();
        Observer.Observe('2 nx', Format(B) + ' ' + CurD(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('DEL:B04');
        Observer.Observe('3 set DEL:B04', Lg());
        Observer.Observe('4 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 nx', 'Yes //0 | c;');
        Observer.Expect('3 set DEL:B04', '');
        Observer.Expect('4 rd', '//0 | ');
        Observer.Expect('5 rows', 'B03/OLD2/3;B02/OLD2/2;B01/OLD2/1;//0; | rB03;rB03;cB03;rB02;rB02;cB02;rB01;rB01;cB01;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_DEL_B01_NoRead()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('DEL:B01');
        Observer.Observe('1 set DEL:B01', Lg());
        Observer.Observe('2 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 set DEL:B01', 'rB02;rB02;cB02;');
        Observer.Expect('2 rd', 'B02/OLD2/2 | ');
        Observer.Expect('3 rows', 'B04/OLD2/4;B03/OLD2/3;B02/OLD2/2;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B02=OLD2;H2:B03=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_DEL_B01_Read()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('DEL:B01');
        Observer.Observe('2 set DEL:B01', Lg());
        Observer.Observe('3 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set DEL:B01', 'rB02;rB02;cB02;');
        Observer.Expect('3 rd', 'B02/OLD2/2 | ');
        Observer.Expect('4 rows', 'B04/OLD2/4;B03/OLD2/3;B02/OLD2/2;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B02=OLD2;H2:B03=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Desc_DEL_B01_Row2()
    var
        Host: TestPage "LT PRR Card Desc";
        B: Boolean;
    begin
        Initialize(4, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurD(Host) + ' | ' + Lg());
        B := Host.Lines.Next();
        Observer.Observe('2 nx', Format(B) + ' ' + CurD(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('DEL:B01');
        Observer.Observe('3 set DEL:B01', Lg());
        Observer.Observe('4 rd', CurD(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsD(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB04;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 nx', 'Yes //0 | c;');
        Observer.Expect('3 set DEL:B01', '');
        Observer.Expect('4 rd', '//0 | ');
        Observer.Expect('5 rows', 'B04/OLD2/4;B03/OLD2/3;B02/OLD2/2;//0; | rB04;rB04;cB04;rB03;rB03;cB03;rB02;rB02;cB02;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B02=OLD2;H2:B03=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_Z_NoRead()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Plain".SetValue('Z');
        Observer.Observe('1 set Z', Lg());
        Observer.Observe('2 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsK(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 set Z', '');
        Observer.Expect('2 rd', 'B01/OLD2/1 | ');
        Observer.Expect('3 rows', 'B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;//0; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_Z_Read()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurK(Host) + ' | ' + Lg());
        Host."Plain".SetValue('Z');
        Observer.Observe('2 set Z', Lg());
        Observer.Observe('3 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsK(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set Z', '');
        Observer.Expect('3 rd', 'B01/OLD2/1 | ');
        Observer.Expect('4 rows', 'B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;//0; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_MODALL_NoRead()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('1 set MODALL', Lg());
        Observer.Observe('2 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsK(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 set MODALL', 'rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('2 rd', 'B01/NEW/1 | ');
        Observer.Expect('3 rows', 'B01/NEW/1;B02/NEW/2;B03/NEW/3;//0; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_MODALL_Read()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurK(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('2 set MODALL', Lg());
        Observer.Observe('3 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsK(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set MODALL', 'rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('3 rd', 'B01/NEW/1 | ');
        Observer.Expect('4 rows', 'B01/NEW/1;B02/NEW/2;B03/NEW/3;//0; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_MOD_B02_NoRead()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('MOD:B02');
        Observer.Observe('1 set MOD:B02', Lg());
        Observer.Observe('2 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsK(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 set MOD:B02', 'rB02;rB02;cB02;');
        Observer.Expect('2 rd', 'B01/OLD2/1 | ');
        Observer.Expect('3 rows', 'B01/OLD2/1;B02/NEW/2;B03/OLD2/3;//0; | rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_MOD_B02_Read()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurK(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MOD:B02');
        Observer.Observe('2 set MOD:B02', Lg());
        Observer.Observe('3 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsK(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set MOD:B02', 'rB02;rB02;cB02;');
        Observer.Expect('3 rd', 'B01/OLD2/1 | ');
        Observer.Expect('4 rows', 'B01/OLD2/1;B02/NEW/2;B03/OLD2/3;//0; | rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_INS_B99_NoRead()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('INS:B99');
        Observer.Observe('1 set INS:B99', Lg());
        Observer.Observe('2 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsK(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 set INS:B99', 'rB99;rB99;cB99;');
        Observer.Expect('2 rd', 'B01/OLD2/1 | ');
        Observer.Expect('3 rows', 'B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;B99/NEW/99;//0; | rB02;rB02;cB02;rB03;rB03;cB03;rB99;rB99;cB99;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_INS_B99_Read()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurK(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('INS:B99');
        Observer.Observe('2 set INS:B99', Lg());
        Observer.Observe('3 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsK(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 set INS:B99', 'rB99;rB99;cB99;');
        Observer.Expect('3 rd', 'B01/OLD2/1 | ');
        Observer.Expect('4 rows', 'B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;B99/NEW/99;//0; | rB02;rB02;cB02;rB03;rB03;cB03;rB99;rB99;cB99;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Filter_Z_NoRead()
    var
        Host: TestPage "LT PRR Card Flt";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Plain".SetValue('Z');
        Observer.Observe('1 set Z', Lg());
        Observer.Observe('2 rd', CurF(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsF(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('1 set Z', '');
        Observer.Expect('2 rd', 'A01/OLD1/1 | ');
        Observer.Expect('3 rows', 'A01/OLD1/1;B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;//0; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Filter_Z_Read()
    var
        Host: TestPage "LT PRR Card Flt";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurF(Host) + ' | ' + Lg());
        Host."Plain".SetValue('Z');
        Observer.Observe('2 set Z', Lg());
        Observer.Observe('3 rd', CurF(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsF(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('1 rd', 'A01/OLD1/1 | ');
        Observer.Expect('2 set Z', '');
        Observer.Expect('3 rd', 'A01/OLD1/1 | ');
        Observer.Expect('4 rows', 'A01/OLD1/1;B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;//0; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Filter_MODALL_NoRead()
    var
        Host: TestPage "LT PRR Card Flt";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('1 set MODALL', Lg());
        Observer.Observe('2 rd', CurF(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsF(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('1 set MODALL', 'rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('2 rd', 'A01/OLD1/1 | ');
        Observer.Expect('3 rows', 'A01/OLD1/1;B01/NEW/1;B02/NEW/2;B03/NEW/3;//0; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Filter_MODALL_Read()
    var
        Host: TestPage "LT PRR Card Flt";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurF(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('2 set MODALL', Lg());
        Observer.Observe('3 rd', CurF(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsF(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('1 rd', 'A01/OLD1/1 | ');
        Observer.Expect('2 set MODALL', 'rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('3 rd', 'A01/OLD1/1 | ');
        Observer.Expect('4 rows', 'A01/OLD1/1;B01/NEW/1;B02/NEW/2;B03/NEW/3;//0; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Filter_MOD_B02_NoRead()
    var
        Host: TestPage "LT PRR Card Flt";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('MOD:B02');
        Observer.Observe('1 set MOD:B02', Lg());
        Observer.Observe('2 rd', CurF(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsF(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('1 set MOD:B02', 'rB02;rB02;cB02;');
        Observer.Expect('2 rd', 'A01/OLD1/1 | ');
        Observer.Expect('3 rows', 'A01/OLD1/1;B01/OLD2/1;B02/NEW/2;B03/OLD2/3;//0; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Filter_MOD_B02_Read()
    var
        Host: TestPage "LT PRR Card Flt";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurF(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MOD:B02');
        Observer.Observe('2 set MOD:B02', Lg());
        Observer.Observe('3 rd', CurF(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsF(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('1 rd', 'A01/OLD1/1 | ');
        Observer.Expect('2 set MOD:B02', 'rB02;rB02;cB02;');
        Observer.Expect('3 rd', 'A01/OLD1/1 | ');
        Observer.Expect('4 rows', 'A01/OLD1/1;B01/OLD2/1;B02/NEW/2;B03/OLD2/3;//0; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Filter_INS_B99_NoRead()
    var
        Host: TestPage "LT PRR Card Flt";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('INS:B99');
        Observer.Observe('1 set INS:B99', Lg());
        Observer.Observe('2 rd', CurF(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsF(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('1 set INS:B99', 'rB99;rB99;cB99;');
        Observer.Expect('2 rd', 'A01/OLD1/1 | ');
        Observer.Expect('3 rows', 'A01/OLD1/1;B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;B99/NEW/99;//0; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;rB99;rB99;cB99;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Filter_INS_B99_Read()
    var
        Host: TestPage "LT PRR Card Flt";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurF(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('INS:B99');
        Observer.Observe('2 set INS:B99', Lg());
        Observer.Observe('3 rd', CurF(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsF(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rB01;rB02;rB03;rA01;rA01;cA01;');
        Observer.Expect('1 rd', 'A01/OLD1/1 | ');
        Observer.Expect('2 set INS:B99', 'rB99;rB99;cB99;');
        Observer.Expect('3 rd', 'A01/OLD1/1 | ');
        Observer.Expect('4 rows', 'A01/OLD1/1;B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;B99/NEW/99;//0; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;rB99;rB99;cB99;c;');
        Observer.Expect('stored', 'n=9 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=1 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_HostMoved_NoRead()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        B := Host.Next();
        Observer.Observe('1 hnext', Format(B) + ' ' + Host."No.".Value() + ' | ' + Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('2 set MODALL', Lg());
        Observer.Observe('3 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsK(Host) + ' | ' + Lg());
        Observer.Observe('5 st', Stored());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 hnext', 'Yes H3 | ');
        Observer.Expect('2 set MODALL', 'rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('3 rd', 'B01/OLD2/1 | ');
        Observer.Expect('4 rows', 'B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;//0; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('5 st', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=2 | H1>H1,H2>H2,H3>H3,');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=2 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S9_Const_HostMoved_Read()
    var
        Host: TestPage "LT PRR Card Const";
        B: Boolean;
    begin
        Initialize(3, false);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurK(Host) + ' | ' + Lg());
        B := Host.Next();
        Observer.Observe('2 hnext', Format(B) + ' ' + Host."No.".Value() + ' | ' + Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('3 set MODALL', Lg());
        Observer.Observe('4 rd', CurK(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsK(Host) + ' | ' + Lg());
        Observer.Observe('6 st', Stored());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2/1 | ');
        Observer.Expect('2 hnext', 'Yes H3 | ');
        Observer.Expect('3 set MODALL', 'rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('4 rd', 'B01/OLD2/1 | ');
        Observer.Expect('5 rows', 'B01/OLD2/1;B02/OLD2/2;B03/OLD2/3;//0; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('6 st', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=2 | H1>H1,H2>H2,H3>H3,');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=2 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;
}

