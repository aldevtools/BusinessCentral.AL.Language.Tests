// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. A part whose OnAfterGetRecord assigns a Rec field, calls CalcFields and sets a page variable; standing on row 1 and row 2.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001); the LT PRR objects of PartReloadR1Fixtures.al
// Probe: al-runner pull request 11052 review, round 1 (host field validate writes the rows of one ListPart; part of 11038). Host: Card with one ListPart "Lines" linked on
//   the host field "Link No." (heads H1 H2 H3, filter H2|H3 on the host). Rows of H2: B01..Bn, Group Code OLD2, Qty = row number; H1: A01; H3: X01 X02; N1 (no head row): N01 N02.
//   Host fields: Plain (no validate), Cmd and "Cmd Sub" (validate runs the command of "LT PRR Ops": NONE reads, MODALL, MOD:<book>, INS:<book>, DEL:<book>, REN:<book>, DELALL,
//   DELFLT:<filter>, DET, RELINK*, CC:<MODALL|INS|SAME>), page variables PgPlain, PgPartUpd (CurrPage.Lines.Page.Update(false) after), PgUpdBefore / PgUpdAfter (CurrPage.Update(false)).
//   Trace of the part: o OnOpenPage, r<book> OnAfterGetRecord, c<book> OnAfterGetCurrRecord; a long trace is cut to its first four and last four entries plus counts.
//   Steps are numbered; rd = the part's current row (Book/Group Code/Qty), rows = all rows by First/Next. A trailing //0 row is the empty line after the last row.
// BC versions: 27, 28, 29 by CI (the local observation was identical on all three)

codeunit 65059 "LT PRR S4 PartValues"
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
    local procedure TryCurX(var Host: TestPage "LT PRR Card X"; var R: Text)
    begin
        R := Host.Lines.Book.Value() + '/' + Host.Lines."Group Code".Value() + '/' + Host.Lines.Qty.Value() + '/' + Host.Lines."Det Count".Value() + '/' + Host.Lines.PV.Value();
    end;

    local procedure CurX(var Host: TestPage "LT PRR Card X"): Text
    var
        R: Text;
    begin
        if not TryCurX(Host, R) then begin
            R := 'ERR ' + GetLastErrorText();
            ClearLastError();
        end;
        exit(R);
    end;

    local procedure RowsX(var Host: TestPage "LT PRR Card X") Result: Text
    var
        L: List of [Text];
        News: Integer;
    begin
        if Host.Lines.First() then
            repeat
                L.Add(Host.Lines.Book.Value() + '/' + Host.Lines."Group Code".Value() + '/' + Host.Lines.Qty.Value() + '/' + Host.Lines."Det Count".Value() + '/' + Host.Lines.PV.Value());
                if Host.Lines."Group Code".Value().StartsWith('NEW') then
                    News += 1;
            until not Host.Lines.Next();
        Result := Condense(L, News);
    end;

    [Test]
    procedure S4_Ctl_Row1()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        Host."Plain".SetValue('Z');
        Observer.Observe('2 set Z', Lg());
        Observer.Observe('3 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 set Z', '');
        Observer.Expect('3 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('4 rows', 'B01/OLD2*/1/1/pv-B01;B02/OLD2*/2/2/pv-B02;B03/OLD2*/3/3/pv-B03;//0/0/pv-B03; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Ctl_Row2()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        B := Host.Lines.Next();
        Observer.Observe('2 nx', Format(B) + ' ' + CurX(Host) + ' | ' + Lg());
        Host."Plain".SetValue('Z');
        Observer.Observe('3 set Z', Lg());
        Observer.Observe('4 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 nx', 'Yes B02/OLD2*/2/2/pv-B02 | rB02;rB02;cB02;');
        Observer.Expect('3 set Z', '');
        Observer.Expect('4 rd', 'B02/OLD2*/2/2/pv-B02 | ');
        Observer.Expect('5 rows', 'B01/OLD2*/1/1/pv-B01;B02/OLD2*/2/2/pv-B02;B03/OLD2*/3/3/pv-B03;//0/0/pv-B03; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_NoWriteVal_Row1()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('NONE');
        Observer.Observe('2 set NONE', Lg());
        Observer.Observe('3 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 set NONE', '');
        Observer.Expect('3 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('4 rows', 'B01/OLD2*/1/1/pv-B01;B02/OLD2*/2/2/pv-B02;B03/OLD2*/3/3/pv-B03;//0/0/pv-B03; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_NoWriteVal_Row2()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        B := Host.Lines.Next();
        Observer.Observe('2 nx', Format(B) + ' ' + CurX(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('NONE');
        Observer.Observe('3 set NONE', Lg());
        Observer.Observe('4 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 nx', 'Yes B02/OLD2*/2/2/pv-B02 | rB02;rB02;cB02;');
        Observer.Expect('3 set NONE', '');
        Observer.Expect('4 rd', 'B02/OLD2*/2/2/pv-B02 | ');
        Observer.Expect('5 rows', 'B01/OLD2*/1/1/pv-B01;B02/OLD2*/2/2/pv-B02;B03/OLD2*/3/3/pv-B03;//0/0/pv-B03; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_ModAll_Row1()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('2 set MODALL', Lg());
        Observer.Observe('3 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 set MODALL', 'rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('3 rd', 'B01/NEW*/1/1/pv-B01 | ');
        Observer.Expect('4 rows', 'B01/NEW*/1/1/pv-B01;B02/NEW*/2/2/pv-B02;B03/NEW*/3/3/pv-B03;//0/0/pv-B03; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_ModAll_Row2()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        B := Host.Lines.Next();
        Observer.Observe('2 nx', Format(B) + ' ' + CurX(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('3 set MODALL', Lg());
        Observer.Observe('4 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 nx', 'Yes B02/OLD2*/2/2/pv-B02 | rB02;rB02;cB02;');
        Observer.Expect('3 set MODALL', 'rB02;rB03;rB02;rB01;rB02;rB02;cB02;');
        Observer.Expect('4 rd', 'B02/NEW*/2/2/pv-B02 | ');
        Observer.Expect('5 rows', 'B01/NEW*/1/1/pv-B01;B02/NEW*/2/2/pv-B02;B03/NEW*/3/3/pv-B03;//0/0/pv-B03; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_ModAll_NoRead()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('MODALL');
        Observer.Observe('1 set MODALL', Lg());
        Observer.Observe('2 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 set MODALL', 'rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('2 rd', 'B01/NEW*/1/1/pv-B01 | ');
        Observer.Expect('3 rows', 'B01/NEW*/1/1/pv-B01;B02/NEW*/2/2/pv-B02;B03/NEW*/3/3/pv-B03;//0/0/pv-B03; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Det_Row1()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('DET');
        Observer.Observe('2 set DET', Lg());
        Observer.Observe('3 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 set DET', '');
        Observer.Expect('3 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('4 rows', 'B01/OLD2*/1/1/pv-B01;B02/OLD2*/2/3/pv-B02;B03/OLD2*/3/4/pv-B03;//0/0/pv-B03; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Det_Row2()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        B := Host.Lines.Next();
        Observer.Observe('2 nx', Format(B) + ' ' + CurX(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('DET');
        Observer.Observe('3 set DET', Lg());
        Observer.Observe('4 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 nx', 'Yes B02/OLD2*/2/2/pv-B02 | rB02;rB02;cB02;');
        Observer.Expect('3 set DET', '');
        Observer.Expect('4 rd', 'B02/OLD2*/2/2/pv-B02 | ');
        Observer.Expect('5 rows', 'B01/OLD2*/1/2/pv-B01;B02/OLD2*/2/3/pv-B02;B03/OLD2*/3/4/pv-B03;//0/0/pv-B03; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_Det_NoRead()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Host."Cmd".SetValue('DET');
        Observer.Observe('1 set DET', Lg());
        Observer.Observe('2 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('3 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 set DET', '');
        Observer.Expect('2 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('3 rows', 'B01/OLD2*/1/1/pv-B01;B02/OLD2*/2/3/pv-B02;B03/OLD2*/3/4/pv-B03;//0/0/pv-B03; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=OLD2;H2:B02=OLD2;..;N1:N01=OLD4;N1:N02=OLD4; new=0 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_ModAllDet_Row1()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MODALLDET');
        Observer.Observe('2 set MODALLDET', Lg());
        Observer.Observe('3 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('4 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 set MODALLDET', 'rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('3 rd', 'B01/NEW*/1/2/pv-B01 | ');
        Observer.Expect('4 rows', 'B01/NEW*/1/2/pv-B01;B02/NEW*/2/3/pv-B02;B03/NEW*/3/4/pv-B03;//0/0/pv-B03; | rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;

    [Test]
    procedure S4_ModAllDet_Row2()
    var
        Host: TestPage "LT PRR Card X";
        B: Boolean;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2|H3');
        Observer.Observe('open', Lg());
        Observer.Observe('1 rd', CurX(Host) + ' | ' + Lg());
        B := Host.Lines.Next();
        Observer.Observe('2 nx', Format(B) + ' ' + CurX(Host) + ' | ' + Lg());
        Host."Cmd".SetValue('MODALLDET');
        Observer.Observe('3 set MODALLDET', Lg());
        Observer.Observe('4 rd', CurX(Host) + ' | ' + Lg());
        Observer.Observe('5 rows', RowsX(Host) + ' | ' + Lg());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open', 'o;rA01;rA01;cA01;rB01;rB02;rB03;rB01;rB01;cB01;');
        Observer.Expect('1 rd', 'B01/OLD2*/1/1/pv-B01 | ');
        Observer.Expect('2 nx', 'Yes B02/OLD2*/2/2/pv-B02 | rB02;rB02;cB02;');
        Observer.Expect('3 set MODALLDET', 'rB02;rB03;rB02;rB01;rB02;rB02;cB02;');
        Observer.Expect('4 rd', 'B02/NEW*/2/3/pv-B02 | ');
        Observer.Expect('5 rows', 'B01/NEW*/1/2/pv-B01;B02/NEW*/2/3/pv-B02;B03/NEW*/3/4/pv-B03;//0/0/pv-B03; | rB01;rB01;cB01;rB02;rB02;cB02;rB03;rB03;cB03;c;');
        Observer.Expect('stored', 'n=8 H1:A01=OLD1;H2:B01=NEW;H2:B02=NEW;..;N1:N01=OLD4;N1:N02=OLD4; new=3 | H1>H1,H2>H2,H3>H3,');
        Observer.Verify();
    end;
}

