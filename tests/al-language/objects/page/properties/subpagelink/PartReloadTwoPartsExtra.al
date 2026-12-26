// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. Controls: the log after parts only, after the rows of the first part, and host pages without the drilldown field.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001); LT PRT objects of PartReloadTwoPartsFixtures.al
// Probe: al-runner issue 11049 (hosts with two parts; part of 11038). Rows: heads H1 and H2 (Group Code OLD1, OLD2). Part table A (LT PRT Line):
//   H1/B OLD1, H2/B OLD2 qty 2, H2/D OLD2 qty 3. Part table B (LT PRT Line B): the same keys with TWO1, TWO2, TWO2. Each cell opens the host filtered to H2,
//   optionally shows part 2 by a drilldown (CurrPage.Update(false)), reads parts, sets one host field, reads both parts. Trace: o<n> OnOpenPage, r<n> OnAfterGetRecord,
//   c<n> OnAfterGetCurrRecord of part n; the log is taken after the open (and drilldown), after the reads before the edit, after the SetValue, and after the first read of each part.
// Fields of the host table: "Group Code" writes the rows of table A, "Code B" the rows of table B, "Code AB" both (each in the table field OnValidate).
// Cell name: <host>_<S same table | T two tables>_<V both visible | H part 2 hidden, never shown | S part 2 hidden, then shown by the drilldown>_R<reads before>_W<A|B|AB written table>.
// One count is open: a Document that shows the same page in both parts logs 2 reloads of the parts (cell DocSame). An earlier local
// probe, not in the corpus, counted 3 with the same values; the cause is not known. Take the counts from the cells of this probe.
// BC versions: 27, 28, 29 by CI

codeunit 99879 "LT PRT Extra Cells"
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

    local procedure Txt1_PRTCardSV(var Host: TestPage "LT PRT Card S V"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTCardSV(var Host: TestPage "LT PRT Card S V") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTCardSV(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTCardSV(Name: Text; var Host: TestPage "LT PRT Card S V"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt1_PRTCardSV(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTCardSV(Host));
    end;

    local procedure Txt2_PRTCardSV(var Host: TestPage "LT PRT Card S V"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTCardSV(var Host: TestPage "LT PRT Card S V") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTCardSV(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTCardSV(Name: Text; var Host: TestPage "LT PRT Card S V"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt2_PRTCardSV(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTCardSV(Host));
    end;

    local procedure Read2h_PRTCardSV(var Host: TestPage "LT PRT Card S V"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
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

    local procedure Txt1_PRTCardPlain(var Host: TestPage "LT PRT Card Plain"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTCardPlain(var Host: TestPage "LT PRT Card Plain") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTCardPlain(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTCardPlain(Name: Text; var Host: TestPage "LT PRT Card Plain"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt1_PRTCardPlain(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTCardPlain(Host));
    end;

    local procedure Txt2_PRTCardPlain(var Host: TestPage "LT PRT Card Plain"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTCardPlain(var Host: TestPage "LT PRT Card Plain") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTCardPlain(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTCardPlain(Name: Text; var Host: TestPage "LT PRT Card Plain"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt2_PRTCardPlain(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTCardPlain(Host));
    end;

    local procedure Read2h_PRTCardPlain(var Host: TestPage "LT PRT Card Plain"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
    end;

    local procedure Txt1_PRTDocPlain(var Host: TestPage "LT PRT Doc Plain"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTDocPlain(var Host: TestPage "LT PRT Doc Plain") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTDocPlain(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTDocPlain(Name: Text; var Host: TestPage "LT PRT Doc Plain"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt1_PRTDocPlain(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTDocPlain(Host));
    end;

    local procedure Txt2_PRTDocPlain(var Host: TestPage "LT PRT Doc Plain"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTDocPlain(var Host: TestPage "LT PRT Doc Plain") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTDocPlain(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTDocPlain(Name: Text; var Host: TestPage "LT PRT Doc Plain"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt2_PRTDocPlain(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTDocPlain(Host));
    end;

    local procedure Read2h_PRTDocPlain(var Host: TestPage "LT PRT Doc Plain"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
    end;

    local procedure Txt1_PRTDocSame(var Host: TestPage "LT PRT Doc Same"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTDocSame(var Host: TestPage "LT PRT Doc Same") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTDocSame(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTDocSame(Name: Text; var Host: TestPage "LT PRT Doc Same"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt1_PRTDocSame(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTDocSame(Host));
    end;

    local procedure Txt2_PRTDocSame(var Host: TestPage "LT PRT Doc Same"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTDocSame(var Host: TestPage "LT PRT Doc Same") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTDocSame(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTDocSame(Name: Text; var Host: TestPage "LT PRT Doc Same"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt2_PRTDocSame(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTDocSame(Host));
    end;

    local procedure Read2h_PRTDocSame(var Host: TestPage "LT PRT Doc Same"; Name: Text)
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
    procedure Card_S_V_Rnone_WA_AfterParts()
    var
        Host: TestPage "LT PRT Card S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('after 1 part', Txt1_PRTCardSV(Host));
        Observer.Observe('after 1 log', Log.Take());
        Observer.Observe('after 2 part', Txt2_PRTCardSV(Host));
        Observer.Observe('after 2 log', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', '');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_S_V_Rnone_WA_AfterRowsOfFirst()
    var
        Host: TestPage "LT PRT Card S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('after 1 part', Txt1_PRTCardSV(Host));
        Observer.Observe('after 1 log', Log.Take());
        Observer.Observe('after 1 rows', Rows1_PRTCardSV(Host));
        Observer.Observe('after 1 rows log', Log.Take());
        Observer.Observe('after 2 part', Txt2_PRTCardSV(Host));
        Observer.Observe('after 2 log', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 1 rows log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', '');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_V_Rnone_WA_AfterParts()
    var
        Host: TestPage "LT PRT Doc S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('after 1 part', Txt1_PRTDocSV(Host));
        Observer.Observe('after 1 log', Log.Take());
        Observer.Observe('after 2 part', Txt2_PRTDocSV(Host));
        Observer.Observe('after 2 log', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', '');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_S_V_Rnone_WA_AfterRowsOfFirst()
    var
        Host: TestPage "LT PRT Doc S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Observer.Observe('after 1 part', Txt1_PRTDocSV(Host));
        Observer.Observe('after 1 log', Log.Take());
        Observer.Observe('after 1 rows', Rows1_PRTDocSV(Host));
        Observer.Observe('after 1 rows log', Log.Take());
        Observer.Observe('after 2 part', Txt2_PRTDocSV(Host));
        Observer.Observe('after 2 log', Log.Take());
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o2;r1 B;r1 B;c1 B;r2 B;r2 B;c2 B;r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r2 B;r2 D;r2 B;r2 B;c2 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 1 rows log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', '');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;

    [Test]
    procedure CardPlain_Rnone_WA()
    var
        Host: TestPage "LT PRT Card Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardPlain('after 1', Host, false);
        Read2_PRTCardPlain('after 2', Host, false);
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
    procedure CardPlain_Rfirst_WA()
    var
        Host: TestPage "LT PRT Card Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardPlain(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardPlain('after 1', Host, false);
        Read2_PRTCardPlain('after 2', Host, false);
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
    procedure CardPlain_Rsecond_WA()
    var
        Host: TestPage "LT PRT Card Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardPlain(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardPlain('after 1', Host, false);
        Read2_PRTCardPlain('after 2', Host, false);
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
    procedure CardPlain_Rboth_WA()
    var
        Host: TestPage "LT PRT Card Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardPlain(Host));
        Observer.Observe('before 2', Txt2_PRTCardPlain(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardPlain('after 1', Host, false);
        Read2_PRTCardPlain('after 2', Host, false);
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
    procedure DocPlain_Rnone_WA()
    var
        Host: TestPage "LT PRT Doc Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocPlain('after 1', Host, false);
        Read2_PRTDocPlain('after 2', Host, false);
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
    procedure DocPlain_Rfirst_WA()
    var
        Host: TestPage "LT PRT Doc Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocPlain(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocPlain('after 1', Host, false);
        Read2_PRTDocPlain('after 2', Host, false);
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
    procedure DocPlain_Rsecond_WA()
    var
        Host: TestPage "LT PRT Doc Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocPlain(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocPlain('after 1', Host, false);
        Read2_PRTDocPlain('after 2', Host, false);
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
    procedure DocPlain_Rboth_WA()
    var
        Host: TestPage "LT PRT Doc Plain";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocPlain(Host));
        Observer.Observe('before 2', Txt2_PRTDocPlain(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocPlain('after 1', Host, false);
        Read2_PRTDocPlain('after 2', Host, false);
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
    procedure DocSame_Rnone_WA()
    var
        Host: TestPage "LT PRT Doc Same";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSame('after 1', Host, false);
        Read2_PRTDocSame('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;r1 B;r1 B;c1 B;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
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
    procedure DocSame_Rfirst_WA()
    var
        Host: TestPage "LT PRT Doc Same";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSame(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSame('after 1', Host, false);
        Read2_PRTDocSame('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;r1 B;r1 B;c1 B;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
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
    procedure DocSame_Rsecond_WA()
    var
        Host: TestPage "LT PRT Doc Same";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTDocSame(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSame('after 1', Host, false);
        Read2_PRTDocSame('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;r1 B;r1 B;c1 B;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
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
    procedure DocSame_Rboth_WA()
    var
        Host: TestPage "LT PRT Doc Same";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTDocSame(Host));
        Observer.Observe('before 2', Txt2_PRTDocSame(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTDocSame('after 1', Host, false);
        Read2_PRTDocSame('after 2', Host, false);
        Host.Close();
        Observer.Observe('stored', Stored());
        Observer.Expect('open log', 'o1;o1;r1 B;r1 B;c1 B;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('before 1', 'B/OLD2/2');
        Observer.Expect('before 2', 'B/OLD2/2');
        Observer.Expect('before log', '');
        Observer.Expect('setvalue log', 'r1 B;r1 D;r1 B;r1 B;c1 B;r1 B;r1 D;r1 B;r1 B;c1 B;');
        Observer.Expect('after 1 part', 'B/NEW2/2');
        Observer.Expect('after 1 log', '');
        Observer.Expect('after 1 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('after 2 part', 'B/NEW2/2');
        Observer.Expect('after 2 log', 'r1 D;r1 D;c1 D;c1 ;');
        Observer.Expect('after 2 rows', 'B/NEW2/2;D/NEW2/3;//0;');
        Observer.Expect('stored', 'H1/B/OLD1;H2/B/NEW2;H2/D/NEW2;|H1/B/TWO1;H2/B/TWO2;H2/D/TWO2;');
        Observer.Verify();
    end;
}
