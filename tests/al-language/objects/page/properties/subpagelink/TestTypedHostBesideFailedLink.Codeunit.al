// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), pages and tables of "PGF Failed Link Beside Tests" (codeunit 56000)
// BC versions: 27.5+
//
// Area: a Card or Document opens on a stored row, and the value a part's SubPageLink puts on its blank line fails its validation in the
//   table (al-runner issue 7392). The part is in the content area. What the host does then:
//   - the test types into the host and calls a part (TypedHost_): every call of a part and of its field, for the part with the refused value and
//     the part beside it, as the first call on a part or a later one, with the stored host row right after it;
//   - the save of that row runs OnModifyRecord, OnModify or a subscriber, is denied or fails (TypedHost_Coded_, TypedHost_Subscriber_);
//   - an action of the host or the OnValidate of a page field runs, with and without typing before it (HostCode_Failed_), and the same
//     pages with an accepted link value as the control (HostCode_Accepted_);
//   - the link reads a Text field whose value changes as it becomes the Code of the part, n1 to N1 (TextLink_);
//   - the same on a List, ListPlus, Worksheet and StandardDialog: Last and SetValue on the part, also after GoToKey onto the row the host stands on.
// Skipped: Next and Previous of a host whose link reads such a Text field (BC 28.5 ends the test with a CLR exception).
// Observed: V and K = OnValidate of the link fields, NEW, AGR and AGCR = the part's triggers (Q. = the second part), ACT = OnAction, FLD = OnValidate of
//   the page field, G.MOD, H.MOD and S.MOD = OnModifyRecord, OnModify and a subscriber to it.
// local object: the host's own triggers and the pages' links are what the tests check
codeunit 56282 "PGF Typed Host Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        LinkLog: Codeunit "PGF Link Log";

    local procedure Initialize()
    var
        LinkRow: Record "PGF Link Row";
        QuietRow: Record "PGF Quiet Row";
        KnownCode: Record "PGF Known Code";
        RelationRow: Record "PGF Relation Row";
        KindFirstRow: Record "PGF Kind First Row";
        CodeFirstRow: Record "PGF Code First Row";
        HostRow: Record "PGF Host Row";
    begin
        Observer.Discard();
        LinkRow.DeleteAll();
        QuietRow.DeleteAll();
        KnownCode.DeleteAll();
        RelationRow.DeleteAll();
        KindFirstRow.DeleteAll();
        CodeFirstRow.DeleteAll();
        HostRow.DeleteAll();
    end;

    local procedure SeedTwoHosts(Refused: Text; QuietRows: Integer)
    var
        HostRow: Record "PGF Host Row";
        QuietRow: Record "PGF Quiet Row";
        i: Integer;
    begin
        for i := 1 to 2 do begin
            HostRow."Code" := 'H' + Format(i);
            HostRow.Note := 'n1';
            HostRow.Kind := 'K1';
            HostRow.Insert();
        end;
        for i := 1 to QuietRows do begin
            QuietRow."Head Code" := 'H1';
            QuietRow."Line No." := i * 10000;
            QuietRow.Descr := 'quiet ' + Format(i);
            QuietRow.Insert();
        end;
        LinkLog.Reset(Refused);
    end;

    local procedure ObserveResult(StepName: Text; Result: Text)
    begin
        if Result <> '' then
            Observer.Observe(StepName, Result);
        Observer.Observe('log-' + StepName, LinkLog.Take());
    end;

    local procedure StoredRows() Result: Text
    var
        HostRow: Record "PGF Host Row";
        LinkRow: Record "PGF Link Row";
    begin
        if HostRow.FindSet() then
            repeat
                Result += HostRow."Code" + ':' + HostRow.Note + ':' + HostRow.Kind + ';';
            until HostRow.Next() = 0;
        if LinkRow.FindSet() then
            repeat
                Result += LinkRow."Head Code" + ' ' + Format(LinkRow."Line No.") + ':' + LinkRow.Descr + ';';
            until LinkRow.Next() = 0;
        Result += QuietStored();
    end;

    local procedure QuietStored() Stored: Text
    var
        QuietRow: Record "PGF Quiet Row";
    begin
        if QuietRow.FindSet() then
            repeat
                Stored += QuietRow.Descr + ';';
            until QuietRow.Next() = 0;
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_Visible()
    // CLAIM: the test typed into the host; whether Visible on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Visible()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_Enabled()
    // CLAIM: the test typed into the host; whether Enabled on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Enabled()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_Caption()
    // CLAIM: the test typed into the host; whether Caption on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', P.Quiet.Caption());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'PGF Quiet Part');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_Editable()
    // CLAIM: the test typed into the host; whether Editable on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Editable()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_First()
    // CLAIM: the test typed into the host; whether First on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.First()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_Next()
    // CLAIM: the test typed into the host; whether Next on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Next()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_Previous()
    // CLAIM: the test typed into the host; whether Previous on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Previous()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_GoToKey()
    // CLAIM: the test typed into the host; whether GoToKey on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.GoToKey('H1', 10000)));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FindFirstField()
    // CLAIM: the test typed into the host; whether FindFirstField on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.FindFirstField(Descr, 'quiet 1')));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldVisible()
    // CLAIM: the test typed into the host; whether FieldVisible on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Descr.Visible()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldEnabled()
    // CLAIM: the test typed into the host; whether FieldEnabled on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Descr.Enabled()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldCaption()
    // CLAIM: the test typed into the host; whether FieldCaption on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', P.Quiet.Descr.Caption());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Descr');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldEditable()
    // CLAIM: the test typed into the host; whether FieldEditable on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Descr.Editable()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_New()
    // CLAIM: the test typed into the host; whether New on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'New'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'DB:ClientInsertDenied New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_Filter()
    // CLAIM: the test typed into the host; whether Filter on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'Filter'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldActivate()
    // CLAIM: the test typed into the host; whether FieldActivate on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldAssertEquals()
    // CLAIM: the test typed into the host; whether FieldAssertEquals on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldAssertEquals'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'TestAssertEquals AssertEquals for Field: Descr Expected = '''', Actual = ''quiet 1''');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldAsInteger()
    // CLAIM: the test typed into the host; whether FieldAsInteger on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldAsInteger'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Argument Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldAsDecimal()
    // CLAIM: the test typed into the host; whether FieldAsDecimal on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldAsDecimal'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'AL:Format The input string ''quiet 1'' was not in a correct format.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldAsBoolean()
    // CLAIM: the test typed into the host; whether FieldAsBoolean on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldAsBoolean'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Argument Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldAsDate()
    // CLAIM: the test typed into the host; whether FieldAsDate on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldAsDate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Argument Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_OtherPart_FieldAsTime()
    // CLAIM: the test typed into the host; whether FieldAsTime on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldAsTime'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'AL:Format The input string ''quiet 1'' was not in a correct format.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_LinesLast_Type_LinesLast()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Lines.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'No');
        Observer.Expect('log-first', '');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_LinesLast_Type_LinesFieldActivate()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Lines.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', TryTypedCardLinkedAfterLines(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'No');
        Observer.Expect('log-first', '');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_LinesLast_Type_QuietLast()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Lines.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', Format(P.Quiet.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'No');
        Observer.Expect('log-first', '');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_LinesLast_Type_QuietFieldActivate()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Lines.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'No');
        Observer.Expect('log-first', '');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_QuietLast_Type_LinesLast()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Quiet.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_QuietLast_Type_LinesFieldActivate()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Quiet.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', TryTypedCardLinkedAfterLines(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_QuietLast_Type_QuietLast()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Quiet.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', Format(P.Quiet.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_QuietLast_Type_QuietFieldActivate()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Quiet.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', TryTypedCardLinkedAfterQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_Refresh()
    // CLAIM: an action that updates the page after the test typed into the host.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        Observer.Observe('stored at refresh', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-refresh', '');
        Observer.Expect('stored at refresh', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_LinkedAfter_PartLast_Refresh()
    // CLAIM: an action that updates the page after the test typed into the host.
    var
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        Observer.Observe('stored at refresh', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-refresh', '');
        Observer.Expect('stored at refresh', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Typed_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Typed_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Typed_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Typed_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedCardCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Typed_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Veto_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModifyRecord answers false.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(veto)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Veto_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord answers false.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('call', TryTypedCardCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(veto)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Veto_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord answers false.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(veto)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Veto_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModifyRecord answers false.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('call', TryTypedCardCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(veto)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Veto_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModifyRecord answers false.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(veto)');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Code_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored at call', 'by code:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Code_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('call', TryTypedCardCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored at call', 'by code:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Code_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored at call', 'by code:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Code_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('call', TryTypedCardCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored at call', 'by code:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Code_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Fail_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Fail_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('call', TryTypedCardCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Fail_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Fail_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('call', TryTypedCardCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Fail_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Pageerror_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(pageerror)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Pageerror_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('call', TryTypedCardCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(pageerror)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Pageerror_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(pageerror)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Pageerror_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('call', TryTypedCardCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(pageerror)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Coded_Pageerror_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(pageerror)');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_Action()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_ActionTwice()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Plain.Invoke();
        ObserveResult('again', '');
        Observer.Observe('stored at again', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_ActionUpdates()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.UpdatePage.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_ActionSaves()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.SavePage.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_ActionChangesRow()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.ChangeRow.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_FieldUpdates()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.PageNote.SetValue('x');
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', 'FLD(n1) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_PartLast_Action()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_Typed_Action()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_Typed_ActionTwice()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Plain.Invoke();
        ObserveResult('again', '');
        Observer.Observe('stored at again', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_Typed_ActionUpdates()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.UpdatePage.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_Typed_ActionSaves()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.SavePage.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_Typed_ActionChangesRow()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.ChangeRow.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_Typed_FieldUpdates()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.PageNote.SetValue('x');
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', 'G.MOD(typed) H.MOD(typed x=n1) FLD(typed) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('stored at run', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_Typed_PartLast_Action()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_ActionFails()
    // CLAIM: whether an action that raises an error of the host runs beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Failing.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Failed_ActionDisabled()
    // CLAIM: whether a disabled action of the host runs beside a link value that failed.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Disabled.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TextLink_Content_SameRow()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Card Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', Format(P.GoToKey('H1')));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', 'V(N1) NEW(N1 0) AGCR(N1 0)');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TextLink_Content_OtherField()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Card Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Kind.SetValue('K9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N1) NEW(N1 0) AGCR(N1 0) V(N1) NEW(N1 0) AGCR(N1 0)');
        Observer.Expect('stored at call', 'H1:n1:K9;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K9;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TextLink_Content_TypeUpper()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Card Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('N9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        ObserveResult('last', Format(P.Lines.Last()));
        Observer.Observe('stored at last', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at call', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('stored at last', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TextLink_Content_TypeLower()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Card Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('n9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        ObserveResult('last', Format(P.Lines.Last()));
        Observer.Observe('stored at last', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N9) NEW(N9 0) AGCR(N9 0) V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at call', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('stored at last', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TextLink_Content_TypeOtherCase()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Card Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('N1');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:N1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TextLink_Content_TypeUpperThenLower()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Card Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('N9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        P.Note.SetValue('n9');
        ObserveResult('again', '');
        Observer.Observe('stored at again', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at call', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-again', 'V(N9) NEW(N9 0) AGCR(N9 0) V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at again', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TextLink_Content_TypeUpperThenOtherField()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Card Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('N9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        P.Kind.SetValue('K9');
        ObserveResult('again', '');
        Observer.Observe('stored at again', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at call', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:N9:K9;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_TypedHost_Subscriber_PartLast()
    // CLAIM: the save of the typed host at this call runs a subscriber of its table.
    var
        HostModify: Codeunit "PGF Host Modify Log";
        P: TestPage "PGF Card Linked After";
    begin
        Initialize();
        BindSubscription(HostModify);
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'S.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_Visible()
    // CLAIM: the test typed into the host; whether Visible on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Visible()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_Enabled()
    // CLAIM: the test typed into the host; whether Enabled on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Enabled()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_Caption()
    // CLAIM: the test typed into the host; whether Caption on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', P.Quiet.Caption());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'PGF Quiet Part');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_Editable()
    // CLAIM: the test typed into the host; whether Editable on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Editable()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_First()
    // CLAIM: the test typed into the host; whether First on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.First()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_Next()
    // CLAIM: the test typed into the host; whether Next on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Next()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_Previous()
    // CLAIM: the test typed into the host; whether Previous on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Previous()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_GoToKey()
    // CLAIM: the test typed into the host; whether GoToKey on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.GoToKey('H1', 10000)));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FindFirstField()
    // CLAIM: the test typed into the host; whether FindFirstField on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.FindFirstField(Descr, 'quiet 1')));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldVisible()
    // CLAIM: the test typed into the host; whether FieldVisible on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Descr.Visible()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldEnabled()
    // CLAIM: the test typed into the host; whether FieldEnabled on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Descr.Enabled()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldCaption()
    // CLAIM: the test typed into the host; whether FieldCaption on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', P.Quiet.Descr.Caption());
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Descr');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldEditable()
    // CLAIM: the test typed into the host; whether FieldEditable on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Quiet.Descr.Editable()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_New()
    // CLAIM: the test typed into the host; whether New on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'New'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'DB:ClientInsertDenied New method failed because Insert is not allowed. Page = PGF Quiet Part, Id = 56710.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_Filter()
    // CLAIM: the test typed into the host; whether Filter on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'Filter'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'Q.NEW(H1 0) Q.AGCR(H1 0) Q.NEW(H1 0) Q.AGCR(H1 0)');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldActivate()
    // CLAIM: the test typed into the host; whether FieldActivate on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldAssertEquals()
    // CLAIM: the test typed into the host; whether FieldAssertEquals on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldAssertEquals'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'TestAssertEquals AssertEquals for Field: Descr Expected = '''', Actual = ''quiet 1''');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldAsInteger()
    // CLAIM: the test typed into the host; whether FieldAsInteger on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldAsInteger'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Argument Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldAsDecimal()
    // CLAIM: the test typed into the host; whether FieldAsDecimal on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldAsDecimal'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'AL:Format The input string ''quiet 1'' was not in a correct format.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldAsBoolean()
    // CLAIM: the test typed into the host; whether FieldAsBoolean on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldAsBoolean'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Argument Invalid Conversion. Source: String, Destination: NavBoolean.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldAsDate()
    // CLAIM: the test typed into the host; whether FieldAsDate on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldAsDate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Argument Invalid Conversion. Source: String, Destination: NavDate.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_OtherPart_FieldAsTime()
    // CLAIM: the test typed into the host; whether FieldAsTime on a part of the content area beside the part whose link value failed stores the row.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldAsTime'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'AL:Format The input string ''quiet 1'' was not in a correct format.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_LinesLast_Type_LinesLast()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Lines.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'No');
        Observer.Expect('log-first', '');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_LinesLast_Type_LinesFieldActivate()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Lines.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', TryTypedDocumentLinkedAfterLines(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'No');
        Observer.Expect('log-first', '');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_LinesLast_Type_QuietLast()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Lines.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', Format(P.Quiet.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'No');
        Observer.Expect('log-first', '');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_LinesLast_Type_QuietFieldActivate()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Lines.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'No');
        Observer.Expect('log-first', '');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_QuietLast_Type_LinesLast()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Quiet.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_QuietLast_Type_LinesFieldActivate()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Quiet.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', TryTypedDocumentLinkedAfterLines(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_QuietLast_Type_QuietLast()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Quiet.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', Format(P.Quiet.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_QuietLast_Type_QuietFieldActivate()
    // CLAIM: a part call before the typing: only the first call on a part of the content area stores the host, Activate always does.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('first', Format(P.Quiet.Last()));
        Observer.Observe('stored at first', StoredRows());
        P.Note.SetValue('again');
        ObserveResult('call', TryTypedDocumentLinkedAfterQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'Q.AGCR(H1 20000)');
        Observer.Expect('stored at first', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:again:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_Refresh()
    // CLAIM: an action that updates the page after the test typed into the host.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        Observer.Observe('stored at refresh', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-refresh', '');
        Observer.Expect('stored at refresh', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_LinkedAfter_PartLast_Refresh()
    // CLAIM: an action that updates the page after the test typed into the host.
    var
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.RefreshPage.Invoke();
        ObserveResult('refresh', '');
        Observer.Observe('stored at refresh', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-refresh', '');
        Observer.Expect('stored at refresh', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Typed_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Typed_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Typed_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Typed_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', TryTypedDocumentCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Typed_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModifyRecord and OnModify run.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Veto_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModifyRecord answers false.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(veto)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Veto_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord answers false.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('call', TryTypedDocumentCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(veto)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Veto_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord answers false.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(veto)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Veto_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModifyRecord answers false.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('call', TryTypedDocumentCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(veto)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Veto_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModifyRecord answers false.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('veto');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(veto)');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Code_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored at call', 'by code:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Code_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('call', TryTypedDocumentCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored at call', 'by code:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Code_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored at call', 'by code:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Code_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('call', TryTypedDocumentCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored at call', 'by code:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Code_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModifyRecord changes the row.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('code');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(code) H.MOD(by code x=n1)');
        Observer.Expect('stored', 'by code:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Fail_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Fail_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('call', TryTypedDocumentCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Fail_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Fail_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('call', TryTypedDocumentCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Fail_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModify raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('fail');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(fail) H.MOD(fail x=n1)');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Pageerror_LinesLast()
    // CLAIM: the save of the typed host at this call: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(pageerror)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Pageerror_LinesFieldSetValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('call', TryTypedDocumentCodedHostLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', 'G.MOD(pageerror)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Pageerror_QuietFieldValue()
    // CLAIM: the save of the typed host at this call: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('call', P.Quiet.Descr.Value());
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'quiet 1');
        Observer.Expect('log-call', 'G.MOD(pageerror)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Pageerror_QuietFieldActivate()
    // CLAIM: the save of the typed host at this call: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('call', TryTypedDocumentCodedHostQuiet(P, 'FieldActivate'));
        Observer.Observe('stored at call', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'done');
        Observer.Expect('log-call', 'G.MOD(pageerror)');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Coded_Pageerror_NoCall()
    // CLAIM: the save of the typed host at Close, without a call on a part: OnModifyRecord raises an error, which BC swallows.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('pageerror');
        ObserveResult('note', '');
        Observer.Observe('stored at note', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-note', '');
        Observer.Expect('stored at note', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(pageerror)');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_Action()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_ActionTwice()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Plain.Invoke();
        ObserveResult('again', '');
        Observer.Observe('stored at again', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_ActionUpdates()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.UpdatePage.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_ActionSaves()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.SavePage.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_ActionChangesRow()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.ChangeRow.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_FieldUpdates()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.PageNote.SetValue('x');
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', 'FLD(n1) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_PartLast_Action()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'n1:K1');
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_Typed_Action()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_Typed_ActionTwice()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Plain.Invoke();
        ObserveResult('again', '');
        Observer.Observe('stored at again', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_Typed_ActionUpdates()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.UpdatePage.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_Typed_ActionSaves()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.SavePage.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_Typed_ActionChangesRow()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.ChangeRow.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_Typed_FieldUpdates()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        P.PageNote.SetValue('x');
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', 'G.MOD(typed) H.MOD(typed x=n1) FLD(typed) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('stored at run', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_Typed_PartLast_Action()
    // CLAIM: whether an action or a field trigger of the host runs, and what the parts read, beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', CodedRows());
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'G.MOD(typed) H.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'typed:K1');
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'typed:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'typed:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_ActionFails()
    // CLAIM: whether an action that raises an error of the host runs beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Failing.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Failed_ActionDisabled()
    // CLAIM: whether a disabled action of the host runs beside a link value that failed.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts();
        P.OpenEdit();
        LinkLog.Take();
        P.Disabled.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', '');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TextLink_Content_SameRow()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Document Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', Format(P.GoToKey('H1')));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'Yes');
        Observer.Expect('log-call', 'V(N1) NEW(N1 0) AGCR(N1 0)');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TextLink_Content_OtherField()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Document Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Kind.SetValue('K9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N1) NEW(N1 0) AGCR(N1 0) V(N1) NEW(N1 0) AGCR(N1 0)');
        Observer.Expect('stored at call', 'H1:n1:K9;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K9;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TextLink_Content_TypeUpper()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Document Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('N9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        ObserveResult('last', Format(P.Lines.Last()));
        Observer.Observe('stored at last', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at call', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('stored at last', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TextLink_Content_TypeLower()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Document Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('n9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        ObserveResult('last', Format(P.Lines.Last()));
        Observer.Observe('stored at last', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N9) NEW(N9 0) AGCR(N9 0) V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at call', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('last', 'No');
        Observer.Expect('log-last', '');
        Observer.Expect('stored at last', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TextLink_Content_TypeOtherCase()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Document Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('N1');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:N1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TextLink_Content_TypeUpperThenLower()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Document Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('N9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        P.Note.SetValue('n9');
        ObserveResult('again', '');
        Observer.Observe('stored at again', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at call', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-again', 'V(N9) NEW(N9 0) AGCR(N9 0) V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at again', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TextLink_Content_TypeUpperThenOtherField()
    // CLAIM: the link reads a Text field that holds n1, the field of the part is a Code (N1); the link value fails: when the part is read again.
    var
        P: TestPage "PGF Document Text Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('N9');
        ObserveResult('call', '');
        Observer.Observe('stored at call', StoredRows());
        P.Kind.SetValue('K9');
        ObserveResult('again', '');
        Observer.Observe('stored at again', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('log-call', 'V(N9) NEW(N9 0) AGCR(N9 0)');
        Observer.Expect('stored at call', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'H1:N9:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:N9:K9;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TypedHost_Subscriber_PartLast()
    // CLAIM: the save of the typed host at this call runs a subscriber of its table.
    var
        HostModify: Codeunit "PGF Host Modify Log";
        P: TestPage "PGF Document Linked After";
    begin
        Initialize();
        BindSubscription(HostModify);
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        P.Note.SetValue('typed');
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', 'S.MOD(typed x=n1)');
        Observer.Expect('stored at call', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:typed:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure List_Untouched_Last()
    // CLAIM: a List opens on a stored row, the link value of its part fails: Last on the part.
    var
        P: TestPage "PGF List Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure List_Untouched_FieldSetValue()
    // CLAIM: a List opens on a stored row, the link value of its part fails: FieldSetValue on the part.
    var
        P: TestPage "PGF List Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', TryTypedListFailedLinkLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure List_SameKey_Last()
    // CLAIM: a List opens on a stored row, the link value of its part fails; GoToKey onto that row: Last on the part.
    var
        P: TestPage "PGF List Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure List_SameKey_FieldSetValue()
    // CLAIM: a List opens on a stored row, the link value of its part fails; GoToKey onto that row: FieldSetValue on the part.
    var
        P: TestPage "PGF List Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('call', TryTypedListFailedLinkLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure List_SameKeyTwice_Last()
    // CLAIM: a List opens on a stored row, the link value of its part fails: two GoToKey onto that row, then Last on the part.
    var
        P: TestPage "PGF List Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('again', Format(P.GoToKey('H1')));
        Observer.Observe('stored at again', StoredRows());
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('again', 'Yes');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Untouched_Last()
    // CLAIM: a ListPlus opens on a stored row, the link value of its part fails: Last on the part.
    var
        P: TestPage "PGF ListPlus Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Untouched_FieldSetValue()
    // CLAIM: a ListPlus opens on a stored row, the link value of its part fails: FieldSetValue on the part.
    var
        P: TestPage "PGF ListPlus Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', TryTypedListPlusFailedLinkLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_SameKey_Last()
    // CLAIM: a ListPlus opens on a stored row, the link value of its part fails; GoToKey onto that row: Last on the part.
    var
        P: TestPage "PGF ListPlus Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_SameKey_FieldSetValue()
    // CLAIM: a ListPlus opens on a stored row, the link value of its part fails; GoToKey onto that row: FieldSetValue on the part.
    var
        P: TestPage "PGF ListPlus Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('call', TryTypedListPlusFailedLinkLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_SameKeyTwice_Last()
    // CLAIM: a ListPlus opens on a stored row, the link value of its part fails: two GoToKey onto that row, then Last on the part.
    var
        P: TestPage "PGF ListPlus Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('again', Format(P.GoToKey('H1')));
        Observer.Observe('stored at again', StoredRows());
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('again', 'Yes');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Untouched_Last()
    // CLAIM: a Worksheet opens on a stored row, the link value of its part fails: Last on the part.
    var
        P: TestPage "PGF Worksheet Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Untouched_FieldSetValue()
    // CLAIM: a Worksheet opens on a stored row, the link value of its part fails: FieldSetValue on the part.
    var
        P: TestPage "PGF Worksheet Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', TryTypedWorksheetFailedLinkLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_SameKey_Last()
    // CLAIM: a Worksheet opens on a stored row, the link value of its part fails; GoToKey onto that row: Last on the part.
    var
        P: TestPage "PGF Worksheet Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_SameKey_FieldSetValue()
    // CLAIM: a Worksheet opens on a stored row, the link value of its part fails; GoToKey onto that row: FieldSetValue on the part.
    var
        P: TestPage "PGF Worksheet Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('call', TryTypedWorksheetFailedLinkLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_SameKeyTwice_Last()
    // CLAIM: a Worksheet opens on a stored row, the link value of its part fails: two GoToKey onto that row, then Last on the part.
    var
        P: TestPage "PGF Worksheet Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('again', Format(P.GoToKey('H1')));
        Observer.Observe('stored at again', StoredRows());
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('again', 'Yes');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure StandardDialog_Untouched_Last()
    // CLAIM: a StandardDialog opens on a stored row, the link value of its part fails: Last on the part.
    var
        P: TestPage "PGF StandardDialog Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure StandardDialog_Untouched_FieldSetValue()
    // CLAIM: a StandardDialog opens on a stored row, the link value of its part fails: FieldSetValue on the part.
    var
        P: TestPage "PGF StandardDialog Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('call', TryTypedStandardDialogFailedLinkLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure StandardDialog_SameKey_Last()
    // CLAIM: a StandardDialog opens on a stored row, the link value of its part fails; GoToKey onto that row: Last on the part.
    var
        P: TestPage "PGF StandardDialog Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure StandardDialog_SameKey_FieldSetValue()
    // CLAIM: a StandardDialog opens on a stored row, the link value of its part fails; GoToKey onto that row: FieldSetValue on the part.
    var
        P: TestPage "PGF StandardDialog Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('call', TryTypedStandardDialogFailedLinkLines(P, 'FieldSetValue'));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'TestRowNotFound The row does not exist on the TestPage.');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    [Test]
    procedure StandardDialog_SameKeyTwice_Last()
    // CLAIM: a StandardDialog opens on a stored row, the link value of its part fails: two GoToKey onto that row, then Last on the part.
    var
        P: TestPage "PGF StandardDialog Failed Link";
    begin
        Initialize();
        SeedTwoHosts('all', 2);
        P.OpenEdit();
        LinkLog.Take();
        ObserveResult('host', Format(P.GoToKey('H1')));
        Observer.Observe('stored at host', StoredRows());
        ObserveResult('again', Format(P.GoToKey('H1')));
        Observer.Observe('stored at again', StoredRows());
        ObserveResult('call', Format(P.Lines.Last()));
        Observer.Observe('stored at call', StoredRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', StoredRows());
        Observer.Expect('host', 'Yes');
        Observer.Expect('log-host', '');
        Observer.Expect('stored at host', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('again', 'Yes');
        Observer.Expect('log-again', '');
        Observer.Expect('stored at again', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('call', 'No');
        Observer.Expect('log-call', '');
        Observer.Expect('stored at call', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'H1:n1:K1;H2:n1:K1;quiet 1;quiet 2;');
        Observer.Verify();
    end;

    local procedure TryTypedCardLinkedAfterQuiet(var P: TestPage "PGF Card Linked After"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallCardLinkedAfterQuiet(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallCardLinkedAfterQuiet(var P: TestPage "PGF Card Linked After"; Call: Text)
    begin
        case Call of
            'New':
                P.Quiet.New();
            'Filter':
                P.Quiet.Filter.SetFilter(Descr, 'x*');
            'FieldActivate':
                P.Quiet.Descr.Activate();
            'FieldAssertEquals':
                P.Quiet.Descr.AssertEquals('');
            'FieldAsInteger':
                if P.Quiet.Descr.AsInteger() = 0 then;
            'FieldAsDecimal':
                if P.Quiet.Descr.AsDecimal() = 0 then;
            'FieldAsBoolean':
                if P.Quiet.Descr.AsBoolean() then;
            'FieldAsDate':
                if P.Quiet.Descr.AsDate() = 0D then;
            'FieldAsTime':
                if P.Quiet.Descr.AsTime() = 0T then;
        end;
    end;

    local procedure TryTypedCardLinkedAfterLines(var P: TestPage "PGF Card Linked After"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallCardLinkedAfterLines(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallCardLinkedAfterLines(var P: TestPage "PGF Card Linked After"; Call: Text)
    begin
        case Call of
            'FieldActivate':
                P.Lines.Descr.Activate();
        end;
    end;

    local procedure TryTypedCardCodedHostLines(var P: TestPage "PGF Card Coded Host"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallCardCodedHostLines(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallCardCodedHostLines(var P: TestPage "PGF Card Coded Host"; Call: Text)
    begin
        case Call of
            'FieldSetValue':
                P.Lines.Descr.SetValue('part');
        end;
    end;

    local procedure TryTypedCardCodedHostQuiet(var P: TestPage "PGF Card Coded Host"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallCardCodedHostQuiet(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallCardCodedHostQuiet(var P: TestPage "PGF Card Coded Host"; Call: Text)
    begin
        case Call of
            'FieldActivate':
                P.Quiet.Descr.Activate();
        end;
    end;

    local procedure TryTypedDocumentLinkedAfterQuiet(var P: TestPage "PGF Document Linked After"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallDocumentLinkedAfterQuiet(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallDocumentLinkedAfterQuiet(var P: TestPage "PGF Document Linked After"; Call: Text)
    begin
        case Call of
            'New':
                P.Quiet.New();
            'Filter':
                P.Quiet.Filter.SetFilter(Descr, 'x*');
            'FieldActivate':
                P.Quiet.Descr.Activate();
            'FieldAssertEquals':
                P.Quiet.Descr.AssertEquals('');
            'FieldAsInteger':
                if P.Quiet.Descr.AsInteger() = 0 then;
            'FieldAsDecimal':
                if P.Quiet.Descr.AsDecimal() = 0 then;
            'FieldAsBoolean':
                if P.Quiet.Descr.AsBoolean() then;
            'FieldAsDate':
                if P.Quiet.Descr.AsDate() = 0D then;
            'FieldAsTime':
                if P.Quiet.Descr.AsTime() = 0T then;
        end;
    end;

    local procedure TryTypedDocumentLinkedAfterLines(var P: TestPage "PGF Document Linked After"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallDocumentLinkedAfterLines(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallDocumentLinkedAfterLines(var P: TestPage "PGF Document Linked After"; Call: Text)
    begin
        case Call of
            'FieldActivate':
                P.Lines.Descr.Activate();
        end;
    end;

    local procedure TryTypedDocumentCodedHostLines(var P: TestPage "PGF Document Coded Host"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallDocumentCodedHostLines(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallDocumentCodedHostLines(var P: TestPage "PGF Document Coded Host"; Call: Text)
    begin
        case Call of
            'FieldSetValue':
                P.Lines.Descr.SetValue('part');
        end;
    end;

    local procedure TryTypedDocumentCodedHostQuiet(var P: TestPage "PGF Document Coded Host"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallDocumentCodedHostQuiet(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallDocumentCodedHostQuiet(var P: TestPage "PGF Document Coded Host"; Call: Text)
    begin
        case Call of
            'FieldActivate':
                P.Quiet.Descr.Activate();
        end;
    end;

    local procedure TryTypedListFailedLinkLines(var P: TestPage "PGF List Failed Link"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallListFailedLinkLines(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallListFailedLinkLines(var P: TestPage "PGF List Failed Link"; Call: Text)
    begin
        case Call of
            'FieldSetValue':
                P.Lines.Descr.SetValue('part');
        end;
    end;

    local procedure TryTypedListPlusFailedLinkLines(var P: TestPage "PGF ListPlus Failed Link"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallListPlusFailedLinkLines(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallListPlusFailedLinkLines(var P: TestPage "PGF ListPlus Failed Link"; Call: Text)
    begin
        case Call of
            'FieldSetValue':
                P.Lines.Descr.SetValue('part');
        end;
    end;

    local procedure TryTypedWorksheetFailedLinkLines(var P: TestPage "PGF Worksheet Failed Link"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallWorksheetFailedLinkLines(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallWorksheetFailedLinkLines(var P: TestPage "PGF Worksheet Failed Link"; Call: Text)
    begin
        case Call of
            'FieldSetValue':
                P.Lines.Descr.SetValue('part');
        end;
    end;

    local procedure TryTypedStandardDialogFailedLinkLines(var P: TestPage "PGF StandardDialog Failed Link"; Call: Text): Text
    begin
        ClearLastError();
        if TryCallStandardDialogFailedLinkLines(P, Call) then
            exit('done');
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCallStandardDialogFailedLinkLines(var P: TestPage "PGF StandardDialog Failed Link"; Call: Text)
    begin
        case Call of
            'FieldSetValue':
                P.Lines.Descr.SetValue('part');
        end;
    end;

    [Test]
    procedure Card_HostCode_Accepted_Action()
    // CLAIM: the control for Card_HostCode_Failed_Action: on the same page, with the link value accepted, the action runs.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts('');
        P.OpenEdit();
        LinkLog.Take();
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', 'ACT(n1) V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Accepted_ActionFails()
    // CLAIM: the control for Card_HostCode_Failed_ActionFails: on the same page, with the link value accepted, the action runs and its error reaches the test.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts('');
        Commit(); // the error of the action rolls the rows back
        P.OpenEdit();
        LinkLog.Take();
        asserterror P.Failing.Invoke();
        Observer.Observe('error', GetLastErrorText());
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('error', 'The action fails.');
        Observer.Expect('log-run', 'ACT(n1)');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_HostCode_Accepted_FieldUpdates()
    // CLAIM: the control for Card_HostCode_Failed_FieldUpdates: on the same page, with the link value accepted, OnValidate of the page field runs.
    var
        P: TestPage "PGF Card Coded Host";
    begin
        Initialize();
        SeedCodedHosts('');
        P.OpenEdit();
        LinkLog.Take();
        P.PageNote.SetValue('x');
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', 'FLD(n1) V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Accepted_Action()
    // CLAIM: the control for Document_HostCode_Failed_Action: on the same page, with the link value accepted, the action runs.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts('');
        P.OpenEdit();
        LinkLog.Take();
        P.Plain.Invoke();
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', 'ACT(n1) V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Accepted_ActionFails()
    // CLAIM: the control for Document_HostCode_Failed_ActionFails: on the same page, with the link value accepted, the action runs and its error reaches the test.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts('');
        Commit(); // the error of the action rolls the rows back
        P.OpenEdit();
        LinkLog.Take();
        asserterror P.Failing.Invoke();
        Observer.Observe('error', GetLastErrorText());
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('error', 'The action fails.');
        Observer.Expect('log-run', 'ACT(n1)');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_HostCode_Accepted_FieldUpdates()
    // CLAIM: the control for Document_HostCode_Failed_FieldUpdates: on the same page, with the link value accepted, OnValidate of the page field runs.
    var
        P: TestPage "PGF Document Coded Host";
    begin
        Initialize();
        SeedCodedHosts('');
        P.OpenEdit();
        LinkLog.Take();
        P.PageNote.SetValue('x');
        ObserveResult('run', '');
        Observer.Observe('stored at run', CodedRows());
        P.Close();
        ObserveResult('close', '');
        Observer.Observe('stored', CodedRows());
        Observer.Expect('log-run', 'FLD(n1) V(H1) NEW(H1 0) AGCR(H1 0) NEW(H1 0) AGCR(H1 0) V(H1) NEW(H1 0) AGCR(H1 0) Q.AGCR(H1 10000)');
        Observer.Expect('stored at run', 'n1:K1');
        Observer.Expect('log-close', '');
        Observer.Expect('stored', 'n1:K1');
        Observer.Verify();
    end;

    local procedure SeedCodedHosts()
    begin
        SeedCodedHosts('all');
    end;

    local procedure SeedCodedHosts(Refused: Text)
    var
        CodedRow: Record "PGF Coded Host Row";
    begin
        CodedRow.DeleteAll();
        SeedTwoHosts(Refused, 2);
        CodedRow."Code" := 'H1';
        CodedRow.Note := 'n1';
        CodedRow.Kind := 'K1';
        CodedRow.Insert();
    end;

    local procedure CodedRows() Result: Text
    var
        CodedRow: Record "PGF Coded Host Row";
    begin
        CodedRow.Get('H1');
        Result := CodedRow.Note + ':' + CodedRow.Kind;
    end;
}

// local object: its own OnModify is under test.
table 56278 "PGF Coded Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Note; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Kind; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        LinkLog: Codeunit "PGF Link Log";
    begin
        LinkLog.Add('H.MOD(' + Note + ' x=' + xRec.Note + ')');
        if Note = 'fail' then
            Error('no change');
    end;
}

codeunit 56281 "PGF Host Modify Log"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"PGF Host Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure LogModify(var Rec: Record "PGF Host Row"; var xRec: Record "PGF Host Row")
    var
        LinkLog: Codeunit "PGF Link Log";
    begin
        LinkLog.Add('S.MOD(' + Rec.Note + ' x=' + xRec.Note + ')');
    end;
}

page 56279 "PGF Card Coded Host"
{
    PageType = Card;
    SourceTable = "PGF Coded Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(PageNote; PageNoteText)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    LinkLog.Add('FLD(' + Rec.Note + ')');
                    CurrPage.Update(false);
                end;
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Plain)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                end;
            }
            action(Failing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                    Error('The action fails.');
                end;
            }
            action(Disabled)
            {
                ApplicationArea = All;
                Enabled = false;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                end;
            }
            action(UpdatePage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                    CurrPage.Update(false);
                end;
            }
            action(SavePage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                    CurrPage.SaveRecord();
                end;
            }
            action(ChangeRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    var
        LinkLog: Codeunit "PGF Link Log";
        PageNoteText: Text;

    trigger OnModifyRecord(): Boolean
    begin
        LinkLog.Add('G.MOD(' + Rec.Note + ')');
        case Rec.Note of
            'veto':
                exit(false);
            'code':
                Rec.Note := 'by code';
            'pageerror':
                Error('no page change');
        end;
        exit(true);
    end;
}

page 56280 "PGF Document Coded Host"
{
    PageType = Document;
    SourceTable = "PGF Coded Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(PageNote; PageNoteText)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    LinkLog.Add('FLD(' + Rec.Note + ')');
                    CurrPage.Update(false);
                end;
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
            part(Quiet; "PGF Quiet Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Plain)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                end;
            }
            action(Failing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                    Error('The action fails.');
                end;
            }
            action(Disabled)
            {
                ApplicationArea = All;
                Enabled = false;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                end;
            }
            action(UpdatePage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                    CurrPage.Update(false);
                end;
            }
            action(SavePage)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                    CurrPage.SaveRecord();
                end;
            }
            action(ChangeRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LinkLog.Add('ACT(' + Rec.Note + ')');
                    Rec.Kind := 'K9';
                    CurrPage.Update(true);
                end;
            }
        }
    }

    var
        LinkLog: Codeunit "PGF Link Log";
        PageNoteText: Text;

    trigger OnModifyRecord(): Boolean
    begin
        LinkLog.Add('G.MOD(' + Rec.Note + ')');
        case Rec.Note of
            'veto':
                exit(false);
            'code':
                Rec.Note := 'by code';
            'pageerror':
                Error('no page change');
        end;
        exit(true);
    end;
}

page 56285 "PGF Card Text Link"
{
    PageType = Card;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Note);
            }
        }
    }
}

page 56286 "PGF Document Text Link"
{
    PageType = Document;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Kind; Rec.Kind) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field(Note);
            }
        }
    }
}

page 56283 "PGF List Failed Link"
{
    PageType = List;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }
}

page 56284 "PGF ListPlus Failed Link"
{
    PageType = ListPlus;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }
}

page 56287 "PGF Worksheet Failed Link"
{
    PageType = Worksheet;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }
}

page 56288 "PGF StandardDialog Failed Link"
{
    PageType = StandardDialog;
    SourceTable = "PGF Host Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            part(Lines; "PGF Link Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }
}
