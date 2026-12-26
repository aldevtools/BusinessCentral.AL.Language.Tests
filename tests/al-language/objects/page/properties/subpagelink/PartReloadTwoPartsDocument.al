// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. The same matrix on a Document host.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001); LT PRT objects of PartReloadTwoPartsFixtures.al
// Probe: al-runner issue 11049 (hosts with two parts; part of 11038). Rows: heads H1 and H2 (Group Code OLD1, OLD2). Part table A (LT PRT Line):
//   H1/B OLD1, H2/B OLD2 qty 2, H2/D OLD2 qty 3. Part table B (LT PRT Line B): the same keys with TWO1, TWO2, TWO2. Each cell opens the host filtered to H2,
//   optionally shows part 2 by a drilldown (CurrPage.Update(false)), reads parts, sets one host field, reads both parts. Trace: o<n> OnOpenPage, r<n> OnAfterGetRecord,
//   c<n> OnAfterGetCurrRecord of part n; the log is taken after the open (and drilldown), after the reads before the edit, after the SetValue, and after the first read of each part.
// Fields of the host table: "Group Code" writes the rows of table A, "Code B" the rows of table B, "Code AB" both (each in the table field OnValidate).
// Cell name: <host>_<S same table | T two tables>_<V both visible | H part 2 hidden, never shown | S part 2 hidden, then shown by the drilldown>_R<reads before>_W<A|B|AB written table>.
// BC versions: 27, 28, 29 by CI

codeunit 99883 "LT PRT Document Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Head: Record "LT PRT Head";
        Line: Record "LT PRT Line";
        LineB: Record "LT PRT Line B";
    begin
        LineB.DeleteAll();
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', 'OLD1');
        AddHead('H2', 'OLD2');
        AddLine('H1', 'B', 'OLD1', 1);
        AddLine('H2', 'B', 'OLD2', 2);
        AddLine('H2', 'D', 'OLD2', 3);
        AddLineB('H1', 'B', 'TWO1', 1);
        AddLineB('H2', 'B', 'TWO2', 2);
        AddLineB('H2', 'D', 'TWO2', 3);
        Commit();
        Log.Reset();
    end;

    local procedure AddHead(No: Code[20]; GroupCode: Code[20])
    var
        Head: Record "LT PRT Head";
    begin
        Head."No." := No;
        Head."Group Code" := GroupCode;
        Head.Insert();
    end;

    local procedure AddLine(HeadNo: Code[20]; Book: Code[10]; GroupCode: Code[20]; Qty: Integer)
    var
        Line: Record "LT PRT Line";
    begin
        Line."Head No." := HeadNo;
        Line.Book := Book;
        Line."Group Code" := GroupCode;
        Line.Qty := Qty;
        Line.Insert();
    end;

    local procedure AddLineB(HeadNo: Code[20]; Book: Code[10]; GroupCode: Code[20]; Qty: Integer)
    var
        Line: Record "LT PRT Line B";
    begin
        Line."Head No." := HeadNo;
        Line.Book := Book;
        Line."Group Code" := GroupCode;
        Line.Qty := Qty;
        Line.Insert();
    end;

    local procedure Stored() Result: Text
    var
        Line: Record "LT PRT Line";
        LineB: Record "LT PRT Line B";
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Head No." + '/' + Line.Book + '/' + Line."Group Code" + ';';
            until Line.Next() = 0;
        Result += '|';
        if LineB.FindSet() then
            repeat
                Result += LineB."Head No." + '/' + LineB.Book + '/' + LineB."Group Code" + ';';
            until LineB.Next() = 0;
    end;

    local procedure Txt1_PRTDocSV(var Host: TestPage "LT PRT Doc S V"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTDocSV(var Host: TestPage "LT PRT Doc S V") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTDocSV(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTDocSV(Name: Text; var Host: TestPage "LT PRT Doc S V"; Hidden: Boolean)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        if Hidden then begin
            asserterror Dummy := Host.P1.Book.Value();
            Observer.ObserveError(Name + ' part');
            asserterror DummyB := Host.P1.First();
            Observer.ObserveError(Name + ' rows');
            exit;
        end;
        Observer.Observe(Name + ' part', Txt1_PRTDocSV(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTDocSV(Host));
    end;

    local procedure Txt2_PRTDocSV(var Host: TestPage "LT PRT Doc S V"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTDocSV(var Host: TestPage "LT PRT Doc S V") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTDocSV(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTDocSV(Name: Text; var Host: TestPage "LT PRT Doc S V"; Hidden: Boolean)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        if Hidden then begin
            asserterror Dummy := Host.P2.Book.Value();
            Observer.ObserveError(Name + ' part');
            asserterror DummyB := Host.P2.First();
            Observer.ObserveError(Name + ' rows');
            exit;
        end;
        Observer.Observe(Name + ' part', Txt2_PRTDocSV(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTDocSV(Host));
    end;

    local procedure Read2h_PRTDocSV(var Host: TestPage "LT PRT Doc S V"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
    end;

    local procedure Txt1_PRTDocSH(var Host: TestPage "LT PRT Doc S H"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTDocSH(var Host: TestPage "LT PRT Doc S H") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTDocSH(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTDocSH(Name: Text; var Host: TestPage "LT PRT Doc S H"; Hidden: Boolean)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        if Hidden then begin
            asserterror Dummy := Host.P1.Book.Value();
            Observer.ObserveError(Name + ' part');
            asserterror DummyB := Host.P1.First();
            Observer.ObserveError(Name + ' rows');
            exit;
        end;
        Observer.Observe(Name + ' part', Txt1_PRTDocSH(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTDocSH(Host));
    end;

    local procedure Txt2_PRTDocSH(var Host: TestPage "LT PRT Doc S H"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTDocSH(var Host: TestPage "LT PRT Doc S H") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTDocSH(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTDocSH(Name: Text; var Host: TestPage "LT PRT Doc S H"; Hidden: Boolean)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        if Hidden then begin
            asserterror Dummy := Host.P2.Book.Value();
            Observer.ObserveError(Name + ' part');
            asserterror DummyB := Host.P2.First();
            Observer.ObserveError(Name + ' rows');
            exit;
        end;
        Observer.Observe(Name + ' part', Txt2_PRTDocSH(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTDocSH(Host));
    end;

    local procedure Read2h_PRTDocSH(var Host: TestPage "LT PRT Doc S H"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
    end;

    local procedure Txt1_PRTDocTV(var Host: TestPage "LT PRT Doc T V"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTDocTV(var Host: TestPage "LT PRT Doc T V") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTDocTV(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTDocTV(Name: Text; var Host: TestPage "LT PRT Doc T V"; Hidden: Boolean)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        if Hidden then begin
            asserterror Dummy := Host.P1.Book.Value();
            Observer.ObserveError(Name + ' part');
            asserterror DummyB := Host.P1.First();
            Observer.ObserveError(Name + ' rows');
            exit;
        end;
        Observer.Observe(Name + ' part', Txt1_PRTDocTV(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTDocTV(Host));
    end;

    local procedure Txt2_PRTDocTV(var Host: TestPage "LT PRT Doc T V"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTDocTV(var Host: TestPage "LT PRT Doc T V") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTDocTV(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTDocTV(Name: Text; var Host: TestPage "LT PRT Doc T V"; Hidden: Boolean)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        if Hidden then begin
            asserterror Dummy := Host.P2.Book.Value();
            Observer.ObserveError(Name + ' part');
            asserterror DummyB := Host.P2.First();
            Observer.ObserveError(Name + ' rows');
            exit;
        end;
        Observer.Observe(Name + ' part', Txt2_PRTDocTV(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTDocTV(Host));
    end;

    local procedure Read2h_PRTDocTV(var Host: TestPage "LT PRT Doc T V"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
    end;

    local procedure Txt1_PRTDocTH(var Host: TestPage "LT PRT Doc T H"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTDocTH(var Host: TestPage "LT PRT Doc T H") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTDocTH(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTDocTH(Name: Text; var Host: TestPage "LT PRT Doc T H"; Hidden: Boolean)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        if Hidden then begin
            asserterror Dummy := Host.P1.Book.Value();
            Observer.ObserveError(Name + ' part');
            asserterror DummyB := Host.P1.First();
            Observer.ObserveError(Name + ' rows');
            exit;
        end;
        Observer.Observe(Name + ' part', Txt1_PRTDocTH(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTDocTH(Host));
    end;

    local procedure Txt2_PRTDocTH(var Host: TestPage "LT PRT Doc T H"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTDocTH(var Host: TestPage "LT PRT Doc T H") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTDocTH(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTDocTH(Name: Text; var Host: TestPage "LT PRT Doc T H"; Hidden: Boolean)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        if Hidden then begin
            asserterror Dummy := Host.P2.Book.Value();
            Observer.ObserveError(Name + ' part');
            asserterror DummyB := Host.P2.First();
            Observer.ObserveError(Name + ' rows');
            exit;
        end;
        Observer.Observe(Name + ' part', Txt2_PRTDocTH(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTDocTH(Host));
    end;

    local procedure Read2h_PRTDocTH(var Host: TestPage "LT PRT Doc T H"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
    end;

    [Test]
    procedure Doc_S_V_Rnone_WA()
    var
        Host: TestPage "LT PRT Doc S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSV('after 1', Host, false);
        Read2_PRTDocSV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_V_Rfirst_WA()
    var
        Host: TestPage "LT PRT Doc S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSV('after 1', Host, false);
        Read2_PRTDocSV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_V_Rsecond_WA()
    var
        Host: TestPage "LT PRT Doc S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocSV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSV('after 1', Host, false);
        Read2_PRTDocSV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_V_Rboth_WA()
    var
        Host: TestPage "LT PRT Doc S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSV(Host));
        Observer.Observe('before 2', Txt2_PRTDocSV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSV('after 1', Host, false);
        Read2_PRTDocSV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_V_Rnone_WA_P2First()
    var
        Host: TestPage "LT PRT Doc S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read2_PRTDocSV('after 2', Host, false);
        Read1_PRTDocSV('after 1', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', '');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_V_Rboth_WA_P2First()
    var
        Host: TestPage "LT PRT Doc S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSV(Host));
        Observer.Observe('before 2', Txt2_PRTDocSV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read2_PRTDocSV('after 2', Host, false);
        Read1_PRTDocSV('after 1', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', '');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', 'r2 D;r2 D;c2 D;c2 ;');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_H_Rnone_WA()
    var
        Host: TestPage "LT PRT Doc S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSH('after 1', Host, false);
        Read2_PRTDocSH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_H_Rfirst_WA()
    var
        Host: TestPage "LT PRT Doc S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSH('after 1', Host, false);
        Read2_PRTDocSH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_H_Rsecond_WA()
    var
        Host: TestPage "LT PRT Doc S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSH('after 1', Host, false);
        Read2_PRTDocSH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_H_Rboth_WA()
    var
        Host: TestPage "LT PRT Doc S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSH(Host));
        Observer.Observe('before 2', Txt2_PRTDocSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSH('after 1', Host, false);
        Read2_PRTDocSH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_S_Rnone_WA()
    var
        Host: TestPage "LT PRT Doc S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSH('after 1', Host, false);
        Read2_PRTDocSH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_S_Rfirst_WA()
    var
        Host: TestPage "LT PRT Doc S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSH('after 1', Host, false);
        Read2_PRTDocSH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_S_Rsecond_WA()
    var
        Host: TestPage "LT PRT Doc S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSH('after 1', Host, false);
        Read2_PRTDocSH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_S_Rboth_WA()
    var
        Host: TestPage "LT PRT Doc S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSH(Host));
        Observer.Observe('before 2', Txt2_PRTDocSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSH('after 1', Host, false);
        Read2_PRTDocSH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rnone_WA()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rnone_WB()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rnone_WAB()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rfirst_WA()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rfirst_WB()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rfirst_WAB()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rsecond_WA()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rsecond_WB()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rsecond_WAB()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rboth_WA()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTV(Host));
        Observer.Observe('before 2', Txt2_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rboth_WB()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTV(Host));
        Observer.Observe('before 2', Txt2_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_V_Rboth_WAB()
    var
        Host: TestPage "LT PRT Doc T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTV(Host));
        Observer.Observe('before 2', Txt2_PRTDocTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTV('after 1', Host, false);
        Read2_PRTDocTV('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rnone_WA()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rnone_WB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rnone_WAB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rfirst_WA()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rfirst_WB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rfirst_WAB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rsecond_WA()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rsecond_WB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rsecond_WAB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rboth_WA()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rboth_WB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_H_Rboth_WAB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rnone_WA()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rnone_WB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rnone_WAB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rfirst_WA()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rfirst_WB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rfirst_WAB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rsecond_WA()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rsecond_WB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rsecond_WAB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rboth_WA()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/TWO2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/TWO2/2;D/TWO2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rboth_WB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/OLD2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/OLD2/2;D/OLD2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/OLD2;H2/D/OLD2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_T_S_Rboth_WAB()
    var
        Host: TestPage "LT PRT Doc T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocTH(Host));
        Observer.Observe('before 2', Txt2_PRTDocTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocTH('after 1', Host, false);
        Read2_PRTDocTH('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/TWO2/2');
        Observer.Expect('before log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/NEW2;H2/D/NEW2;');
        Observer.Verify();
    end;
}

