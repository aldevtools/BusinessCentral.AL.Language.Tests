// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. Card host with two parts, every combination of visibility, reads before the edit, tables and written table.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001); LT PRT objects of PartReloadTwoPartsFixtures.al
// Probe: al-runner issue 11049 (hosts with two parts; part of 11038). Rows: heads H1 and H2 (Group Code OLD1, OLD2). Part table A (LT PRT Line):
//   H1/B OLD1, H2/B OLD2 qty 2, H2/D OLD2 qty 3. Part table B (LT PRT Line B): the same keys with TWO1, TWO2, TWO2. Each cell opens the host filtered to H2,
//   optionally shows part 2 by a drilldown (CurrPage.Update(false)), reads parts, sets one host field, reads both parts. Trace: o<n> OnOpenPage, r<n> OnAfterGetRecord,
//   c<n> OnAfterGetCurrRecord of part n; the log is taken after the open (and drilldown), after the reads before the edit, after the SetValue, and after the first read of each part.
// Fields of the host table: "Group Code" writes the rows of table A, "Code B" the rows of table B, "Code AB" both (each in the table field OnValidate).
// Cell name: <host>_<S same table | T two tables>_<V both visible | H part 2 hidden, never shown | S part 2 hidden, then shown by the drilldown>_R<reads before>_W<A|B|AB written table>.
// BC versions: 27, 28, 29 by CI

codeunit 99882 "LT PRT Card Tests"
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

    local procedure Txt1_PRTCardSH(var Host: TestPage "LT PRT Card S H"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTCardSH(var Host: TestPage "LT PRT Card S H") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTCardSH(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTCardSH(Name: Text; var Host: TestPage "LT PRT Card S H"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt1_PRTCardSH(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTCardSH(Host));
    end;

    local procedure Txt2_PRTCardSH(var Host: TestPage "LT PRT Card S H"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTCardSH(var Host: TestPage "LT PRT Card S H") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTCardSH(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTCardSH(Name: Text; var Host: TestPage "LT PRT Card S H"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt2_PRTCardSH(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTCardSH(Host));
    end;

    local procedure Read2h_PRTCardSH(var Host: TestPage "LT PRT Card S H"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
    end;

    local procedure Txt1_PRTCardTV(var Host: TestPage "LT PRT Card T V"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTCardTV(var Host: TestPage "LT PRT Card T V") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTCardTV(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTCardTV(Name: Text; var Host: TestPage "LT PRT Card T V"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt1_PRTCardTV(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTCardTV(Host));
    end;

    local procedure Txt2_PRTCardTV(var Host: TestPage "LT PRT Card T V"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTCardTV(var Host: TestPage "LT PRT Card T V") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTCardTV(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTCardTV(Name: Text; var Host: TestPage "LT PRT Card T V"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt2_PRTCardTV(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTCardTV(Host));
    end;

    local procedure Read2h_PRTCardTV(var Host: TestPage "LT PRT Card T V"; Name: Text)
    var
        Dummy: Text;
        DummyB: Boolean;
    begin
        asserterror Dummy := Host.P2.Book.Value();
        Observer.ObserveError(Name + ' part');
        asserterror DummyB := Host.P2.First();
        Observer.ObserveError(Name + ' rows');
    end;

    local procedure Txt1_PRTCardTH(var Host: TestPage "LT PRT Card T H"): Text
    begin
        exit(Host.P1.Book.Value() + '/' + Host.P1."Group Code".Value() + '/' + Host.P1.Qty.Value());
    end;

    local procedure Rows1_PRTCardTH(var Host: TestPage "LT PRT Card T H") Rows: Text
    begin
        if Host.P1.First() then
            repeat
                Rows += Txt1_PRTCardTH(Host) + ';';
            until not Host.P1.Next();
    end;

    local procedure Read1_PRTCardTH(Name: Text; var Host: TestPage "LT PRT Card T H"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt1_PRTCardTH(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows1_PRTCardTH(Host));
    end;

    local procedure Txt2_PRTCardTH(var Host: TestPage "LT PRT Card T H"): Text
    begin
        exit(Host.P2.Book.Value() + '/' + Host.P2."Group Code".Value() + '/' + Host.P2.Qty.Value());
    end;

    local procedure Rows2_PRTCardTH(var Host: TestPage "LT PRT Card T H") Rows: Text
    begin
        if Host.P2.First() then
            repeat
                Rows += Txt2_PRTCardTH(Host) + ';';
            until not Host.P2.Next();
    end;

    local procedure Read2_PRTCardTH(Name: Text; var Host: TestPage "LT PRT Card T H"; Hidden: Boolean)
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
        Observer.Observe(Name + ' part', Txt2_PRTCardTH(Host));
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' rows', Rows2_PRTCardTH(Host));
    end;

    local procedure Read2h_PRTCardTH(var Host: TestPage "LT PRT Card T H"; Name: Text)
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
    procedure Card_S_V_Rnone_WA()
    var
        Host: TestPage "LT PRT Card S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSV('after 1', Host, false);
        Read2_PRTCardSV('after 2', Host, false);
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
    procedure Card_S_V_Rfirst_WA()
    var
        Host: TestPage "LT PRT Card S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardSV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSV('after 1', Host, false);
        Read2_PRTCardSV('after 2', Host, false);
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
    procedure Card_S_V_Rsecond_WA()
    var
        Host: TestPage "LT PRT Card S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardSV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSV('after 1', Host, false);
        Read2_PRTCardSV('after 2', Host, false);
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
    procedure Card_S_V_Rboth_WA()
    var
        Host: TestPage "LT PRT Card S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardSV(Host));
        Observer.Observe('before 2', Txt2_PRTCardSV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSV('after 1', Host, false);
        Read2_PRTCardSV('after 2', Host, false);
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
    procedure Card_S_V_Rnone_WA_P2First()
    var
        Host: TestPage "LT PRT Card S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read2_PRTCardSV('after 2', Host, false);
        Read1_PRTCardSV('after 1', Host, false);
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
    procedure Card_S_V_Rboth_WA_P2First()
    var
        Host: TestPage "LT PRT Card S V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardSV(Host));
        Observer.Observe('before 2', Txt2_PRTCardSV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read2_PRTCardSV('after 2', Host, false);
        Read1_PRTCardSV('after 1', Host, false);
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
    procedure Card_S_H_Rnone_WA()
    var
        Host: TestPage "LT PRT Card S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSH('after 1', Host, false);
        Read2_PRTCardSH('after 2', Host, false);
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
    procedure Card_S_H_Rfirst_WA()
    var
        Host: TestPage "LT PRT Card S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSH('after 1', Host, false);
        Read2_PRTCardSH('after 2', Host, false);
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
    procedure Card_S_H_Rsecond_WA()
    var
        Host: TestPage "LT PRT Card S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSH('after 1', Host, false);
        Read2_PRTCardSH('after 2', Host, false);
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
    procedure Card_S_H_Rboth_WA()
    var
        Host: TestPage "LT PRT Card S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardSH(Host));
        Observer.Observe('before 2', Txt2_PRTCardSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSH('after 1', Host, false);
        Read2_PRTCardSH('after 2', Host, false);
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
    procedure Card_S_S_Rnone_WA()
    var
        Host: TestPage "LT PRT Card S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSH('after 1', Host, false);
        Read2_PRTCardSH('after 2', Host, false);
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
    procedure Card_S_S_Rfirst_WA()
    var
        Host: TestPage "LT PRT Card S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSH('after 1', Host, false);
        Read2_PRTCardSH('after 2', Host, false);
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
    procedure Card_S_S_Rsecond_WA()
    var
        Host: TestPage "LT PRT Card S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSH('after 1', Host, false);
        Read2_PRTCardSH('after 2', Host, false);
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
    procedure Card_S_S_Rboth_WA()
    var
        Host: TestPage "LT PRT Card S H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardSH(Host));
        Observer.Observe('before 2', Txt2_PRTCardSH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardSH('after 1', Host, false);
        Read2_PRTCardSH('after 2', Host, false);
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
    procedure Card_T_V_Rnone_WA()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rnone_WB()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rnone_WAB()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rfirst_WA()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rfirst_WB()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rfirst_WAB()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rsecond_WA()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rsecond_WB()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rsecond_WAB()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rboth_WA()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTV(Host));
        Observer.Observe('before 2', Txt2_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rboth_WB()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTV(Host));
        Observer.Observe('before 2', Txt2_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_V_Rboth_WAB()
    var
        Host: TestPage "LT PRT Card T V";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTV(Host));
        Observer.Observe('before 2', Txt2_PRTCardTV(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTV('after 1', Host, false);
        Read2_PRTCardTV('after 2', Host, false);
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
    procedure Card_T_H_Rnone_WA()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rnone_WB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rnone_WAB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rfirst_WA()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rfirst_WB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rfirst_WAB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rsecond_WA()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rsecond_WB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rsecond_WAB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rboth_WA()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rboth_WB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_H_Rboth_WAB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rnone_WA()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rnone_WB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rnone_WAB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rfirst_WA()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rfirst_WB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rfirst_WAB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rsecond_WA()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rsecond_WB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rsecond_WAB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rboth_WA()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Group Code".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rboth_WB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code B".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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
    procedure Card_T_S_Rboth_WAB()
    var
        Host: TestPage "LT PRT Card T H";
    begin
        Initialize();
        Host.OpenEdit();
        Host.Filter.SetFilter("No.", 'H2');
        Host.ShowBooks.DrillDown();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('before 1', Txt1_PRTCardTH(Host));
        Observer.Observe('before 2', Txt2_PRTCardTH(Host));
        Observer.Observe('before log', Log.Take());
        Host."Code AB".SetValue('NEW2');
        Observer.Observe('setvalue log', Log.Take());
        Read1_PRTCardTH('after 1', Host, false);
        Read2_PRTCardTH('after 2', Host, false);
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

