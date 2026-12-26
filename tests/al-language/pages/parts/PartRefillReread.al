// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-assertequals-method
// Scope: in-scope
// local object: further reads of a part after a first AssertEquals while the part's refill has run
// Fixtures used: Probe Observer (codeunit 69160); tables and pages of PartRefillCardAction.al ("LT PFU Round Card"); own test codeunit 79095
// Probe (al-runner issue 11748, follow-up of PartRefillCardAction.al). On the Round Card of "LT PFU Tests", OpenEdit and OpenView,
//   the test filters the part on Component No. to SADDLE, calls First(), takes a host step and reads the part several times.
//   Codeunit 79077 reads directly in the test body, and its first-read cells after the action and GoToRecord show the same values.
//   198 cells. The first 170 read inside a [TryFunction]:
//   150 after the action, GoToRecord to the shown row, or no step as the control: a first AssertEquals (of Component No., of
//   Round, or a failing one of Round) or AsInteger() of Round, then a second read (AssertEquals of either control, a failing one
//   of Round, Value() of either, or AsInteger() of Round), and a chain of seven reads.
//   20 after the action and GoToRecord: on OpenEdit, Value() of either control as the first read, then further reads; on both, a
//   failing AssertEquals of Component No. and AsInteger() of it, as the first read or after one of Round.
//   The last 28, after the action and GoToRecord, none without a step:
//   16 with a read failing under asserterror (first: AssertEquals of Round or of Component No., or AsInteger() of Component No.;
//   or a failing AssertEquals of Round after a good one), and 4 with another error under asserterror between two reads, each
//   followed by direct reads. The row the test inserted in the host table is not committed in these 20.
//   4 on OpenView with Value() of either control as the first read, reading inside a [TryFunction] after it.
//   4 with a Commit() after a first AssertEquals and after a second, then direct reads.
// Fact: every good AssertEquals and Value() of Component No. sees SADDLE, and every good read of Round in one test the same
//   round: 5 after the action, 3 after GoToRecord and 2 with no step, also after a failing read, another error under asserterror
//   or a Commit(). A failing AssertEquals raises the usual error (code TestAssertEquals) with the shown value as Actual.
//   AsInteger() of Component No. raises "Invalid Conversion. Source: String, Destination: NavInteger." (code Argument). Asserted
//   from the observe runs of this pull request and of the one before it on BC 27.5, 28.5 and 29.0, which agree.
// Not measured: hosts other than the Round Card; host steps other than the action and GoToRecord; a second filter or a move
//   between the reads; other As* methods; a trapped Page.Run.
// BC versions: 27, 28, 29

codeunit 79095 "LT PFU Reread Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Host: Record "LT PFU Host";
        Kind: Option AssertComponent,AssertRound,AssertFails,ValueComponent,ValueRound,AsInteger,AssertFailsComponent,AsIntegerComponent;

    local procedure Initialize()
    var
        Line: Record "LT PFU Line";
        RoundLine: Record "LT PFU Round Line";
        SelectLine: Record "LT PFU Select Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        RoundLine.DeleteAll();
        SelectLine.DeleteAll();
        Host."No." := 'KIT';
        Host.Insert();
    end;

    local procedure Open(var Card: TestPage "LT PFU Round Card"; Edit: Boolean)
    begin
        Host.Get('KIT');
        if Edit then
            Card.OpenEdit()
        else
            Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Observer.Observe('found', Format(Card.Lines.First(), 0, 9));
    end;

    local procedure Read(var Card: TestPage "LT PFU Round Card"; Name: Text; ReadKind: Option; Round: Integer)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryRead(Card, ReadKind, Round, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryRead(var Card: TestPage "LT PFU Round Card"; ReadKind: Option; Round: Integer; var Result: Text)
    begin
        Result := 'ok';
        case ReadKind of
            Kind::AssertComponent:
                Card.Lines."Component No.".AssertEquals('SADDLE');
            Kind::AssertRound:
                Card.Lines.Round.AssertEquals(Round);
            Kind::AssertFails:
                Card.Lines.Round.AssertEquals(999);
            Kind::ValueComponent:
                Result := Card.Lines."Component No.".Value();
            Kind::ValueRound:
                Result := Card.Lines.Round.Value();
            Kind::AsInteger:
                Result := Format(Card.Lines.Round.AsInteger(), 0, 9);
            Kind::AssertFailsComponent:
                Card.Lines."Component No.".AssertEquals('NONE');
            Kind::AsIntegerComponent:
                Result := Format(Card.Lines."Component No.".AsInteger(), 0, 9);
        end;
    end;

    [Test]
    procedure OpenEdit_Action_AssertComponent_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertComponent_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertComponent_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AssertFails, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertComponent_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertComponent_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertComponent_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertRound_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertRound_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertRound_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AssertFails, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertRound_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertRound_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertRound_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertFails_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertFails_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertFails_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::AssertFails, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertFails_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertFails_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertFails_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AsInteger_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AsInteger_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AsInteger_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::AssertFails, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AsInteger_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AsInteger_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AsInteger_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertComponent_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertComponent_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertComponent_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AssertFails, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertComponent_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertComponent_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertComponent_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertRound_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertRound_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertRound_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AssertFails, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertRound_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertRound_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertRound_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertFails_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertFails_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertFails_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::AssertFails, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertFails_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertFails_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertFails_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AsInteger_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AsInteger_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AsInteger_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::AssertFails, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AsInteger_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AsInteger_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AsInteger_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertComponent_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AssertComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertComponent_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertComponent_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AssertFails, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertComponent_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertComponent_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::ValueRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertComponent_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AsInteger, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertRound_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::AssertComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertRound_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertRound_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::AssertFails, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertRound_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertRound_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::ValueRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertRound_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::AsInteger, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertFails_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::AssertComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertFails_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertFails_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::AssertFails, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertFails_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertFails_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::ValueRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AssertFails_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::AsInteger, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AsInteger_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::AssertComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AsInteger_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AsInteger_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::AssertFails, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AsInteger_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AsInteger_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::ValueRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_AsInteger_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::AsInteger, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertComponent_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertComponent_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertComponent_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AssertFails, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertComponent_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertComponent_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertComponent_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertRound_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertRound_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertRound_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AssertFails, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertRound_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertRound_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertRound_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertFails_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertFails_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertFails_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::AssertFails, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertFails_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertFails_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertFails_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFails, 5);
        Read(Card, 'read2', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AsInteger_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AsInteger_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AsInteger_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::AssertFails, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AsInteger_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AsInteger_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AsInteger_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsInteger, 5);
        Read(Card, 'read2', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertComponent_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertComponent_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertComponent_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AssertFails, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertComponent_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertComponent_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertComponent_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertRound_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertRound_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertRound_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AssertFails, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertRound_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertRound_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertRound_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertFails_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertFails_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertFails_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::AssertFails, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertFails_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertFails_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertFails_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFails, 3);
        Read(Card, 'read2', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AsInteger_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AsInteger_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AsInteger_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::AssertFails, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AsInteger_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AsInteger_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AsInteger_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsInteger, 3);
        Read(Card, 'read2', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertComponent_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AssertComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertComponent_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertComponent_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AssertFails, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertComponent_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertComponent_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::ValueRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertComponent_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AsInteger, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertRound_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::AssertComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertRound_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertRound_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::AssertFails, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertRound_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertRound_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::ValueRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertRound_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertRound, 2);
        Read(Card, 'read2', Kind::AsInteger, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertFails_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::AssertComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertFails_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertFails_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::AssertFails, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertFails_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertFails_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::ValueRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AssertFails_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertFails, 2);
        Read(Card, 'read2', Kind::AsInteger, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AsInteger_ThenAssertComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::AssertComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AsInteger_ThenAssertRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AsInteger_ThenAssertFails()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::AssertFails, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AsInteger_ThenValueComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AsInteger_ThenValueRound()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::ValueRound, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_AsInteger_ThenAsInteger()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AsInteger, 2);
        Read(Card, 'read2', Kind::AsInteger, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '2');
        Observer.Expect('read2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_ChainOfReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Read(Card, 'read3', Kind::AssertFails, 5);
        Read(Card, 'read4', Kind::ValueRound, 5);
        Read(Card, 'read5', Kind::AsInteger, 5);
        Read(Card, 'read6', Kind::AssertComponent, 5);
        Read(Card, 'read7', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read3|code', 'TestAssertEquals');
        Observer.Expect('read4', '5');
        Observer.Expect('read5', '5');
        Observer.Expect('read6', 'ok');
        Observer.Expect('read7', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_ChainOfReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Read(Card, 'read3', Kind::AssertFails, 3);
        Read(Card, 'read4', Kind::ValueRound, 3);
        Read(Card, 'read5', Kind::AsInteger, 3);
        Read(Card, 'read6', Kind::AssertComponent, 3);
        Read(Card, 'read7', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read3|code', 'TestAssertEquals');
        Observer.Expect('read4', '3');
        Observer.Expect('read5', '3');
        Observer.Expect('read6', 'ok');
        Observer.Expect('read7', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoStep_ChainOfReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Read(Card, 'read3', Kind::AssertFails, 2);
        Read(Card, 'read4', Kind::ValueRound, 2);
        Read(Card, 'read5', Kind::AsInteger, 2);
        Read(Card, 'read6', Kind::AssertComponent, 2);
        Read(Card, 'read7', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read3|code', 'TestAssertEquals');
        Observer.Expect('read4', '2');
        Observer.Expect('read5', '2');
        Observer.Expect('read6', 'ok');
        Observer.Expect('read7', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_ChainOfReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertComponent, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Read(Card, 'read3', Kind::AssertFails, 5);
        Read(Card, 'read4', Kind::ValueRound, 5);
        Read(Card, 'read5', Kind::AsInteger, 5);
        Read(Card, 'read6', Kind::AssertComponent, 5);
        Read(Card, 'read7', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read3|code', 'TestAssertEquals');
        Observer.Expect('read4', '5');
        Observer.Expect('read5', '5');
        Observer.Expect('read6', 'ok');
        Observer.Expect('read7', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_ChainOfReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertComponent, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Read(Card, 'read3', Kind::AssertFails, 3);
        Read(Card, 'read4', Kind::ValueRound, 3);
        Read(Card, 'read5', Kind::AsInteger, 3);
        Read(Card, 'read6', Kind::AssertComponent, 3);
        Read(Card, 'read7', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read3|code', 'TestAssertEquals');
        Observer.Expect('read4', '3');
        Observer.Expect('read5', '3');
        Observer.Expect('read6', 'ok');
        Observer.Expect('read7', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_NoStep_ChainOfReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Read(Card, 'read1', Kind::AssertComponent, 2);
        Read(Card, 'read2', Kind::AssertRound, 2);
        Read(Card, 'read3', Kind::AssertFails, 2);
        Read(Card, 'read4', Kind::ValueRound, 2);
        Read(Card, 'read5', Kind::AsInteger, 2);
        Read(Card, 'read6', Kind::AssertComponent, 2);
        Read(Card, 'read7', Kind::ValueComponent, 2);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''2''');
        Observer.Expect('read3|code', 'TestAssertEquals');
        Observer.Expect('read4', '2');
        Observer.Expect('read5', '2');
        Observer.Expect('read6', 'ok');
        Observer.Expect('read7', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_ValueRoundFirst_ChainOfAsserts()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::ValueRound, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Read(Card, 'read3', Kind::AssertRound, 5);
        Read(Card, 'read4', Kind::AssertFails, 5);
        Read(Card, 'read5', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', 'ok');
        Observer.Expect('read4|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read4|code', 'TestAssertEquals');
        Observer.Expect('read5', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_ValueComponentFirst_ChainOfAsserts()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::ValueComponent, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Read(Card, 'read3', Kind::AssertComponent, 5);
        Read(Card, 'read4', Kind::AsInteger, 5);
        Read(Card, 'read5', Kind::ValueComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'SADDLE');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', 'ok');
        Observer.Expect('read4', '5');
        Observer.Expect('read5', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertFailsComponent_ThenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFailsComponent, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Read(Card, 'read3', Kind::ValueRound, 5);
        Read(Card, 'read4', Kind::AssertFailsComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', '5');
        Observer.Expect('read4|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read4|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertRound_ThenAssertFailsComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AssertFailsComponent, 5);
        Read(Card, 'read3', Kind::ValueComponent, 5);
        Read(Card, 'read4', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Expect('read3', 'SADDLE');
        Observer.Expect('read4', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertRound_ThenAsIntegerComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AsIntegerComponent, 5);
        Read(Card, 'read3', Kind::ValueComponent, 5);
        Read(Card, 'read4', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read2|code', 'Argument');
        Observer.Expect('read3', 'SADDLE');
        Observer.Expect('read4', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AsIntegerComponentFirst_ThenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsIntegerComponent, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Read(Card, 'read3', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read1|code', 'Argument');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertFailsComponent_ThenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertFailsComponent, 5);
        Read(Card, 'read2', Kind::AssertComponent, 5);
        Read(Card, 'read3', Kind::ValueRound, 5);
        Read(Card, 'read4', Kind::AssertFailsComponent, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', '5');
        Observer.Expect('read4|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read4|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertRound_ThenAssertFailsComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AssertFailsComponent, 5);
        Read(Card, 'read3', Kind::ValueComponent, 5);
        Read(Card, 'read4', Kind::AsInteger, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Expect('read3', 'SADDLE');
        Observer.Expect('read4', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertRound_ThenAsIntegerComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AssertRound, 5);
        Read(Card, 'read2', Kind::AsIntegerComponent, 5);
        Read(Card, 'read3', Kind::ValueComponent, 5);
        Read(Card, 'read4', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read2|code', 'Argument');
        Observer.Expect('read3', 'SADDLE');
        Observer.Expect('read4', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AsIntegerComponentFirst_ThenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Read(Card, 'read1', Kind::AsIntegerComponent, 5);
        Read(Card, 'read2', Kind::AssertRound, 5);
        Read(Card, 'read3', Kind::ValueRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read1|code', 'Argument');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_ValueRoundFirst_ChainOfAsserts()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::ValueRound, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Read(Card, 'read3', Kind::AssertRound, 3);
        Read(Card, 'read4', Kind::AssertFails, 3);
        Read(Card, 'read5', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', 'ok');
        Observer.Expect('read4|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read4|code', 'TestAssertEquals');
        Observer.Expect('read5', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_ValueComponentFirst_ChainOfAsserts()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::ValueComponent, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Read(Card, 'read3', Kind::AssertComponent, 3);
        Read(Card, 'read4', Kind::AsInteger, 3);
        Read(Card, 'read5', Kind::ValueComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'SADDLE');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', 'ok');
        Observer.Expect('read4', '3');
        Observer.Expect('read5', 'SADDLE');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertFailsComponent_ThenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFailsComponent, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Read(Card, 'read3', Kind::ValueRound, 3);
        Read(Card, 'read4', Kind::AssertFailsComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', '3');
        Observer.Expect('read4|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read4|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertRound_ThenAssertFailsComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AssertFailsComponent, 3);
        Read(Card, 'read3', Kind::ValueComponent, 3);
        Read(Card, 'read4', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Expect('read3', 'SADDLE');
        Observer.Expect('read4', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertRound_ThenAsIntegerComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AsIntegerComponent, 3);
        Read(Card, 'read3', Kind::ValueComponent, 3);
        Read(Card, 'read4', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read2|code', 'Argument');
        Observer.Expect('read3', 'SADDLE');
        Observer.Expect('read4', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AsIntegerComponentFirst_ThenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsIntegerComponent, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Read(Card, 'read3', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read1|code', 'Argument');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertFailsComponent_ThenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertFailsComponent, 3);
        Read(Card, 'read2', Kind::AssertComponent, 3);
        Read(Card, 'read3', Kind::ValueRound, 3);
        Read(Card, 'read4', Kind::AssertFailsComponent, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', '3');
        Observer.Expect('read4|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read4|code', 'TestAssertEquals');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertRound_ThenAssertFailsComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AssertFailsComponent, 3);
        Read(Card, 'read3', Kind::ValueComponent, 3);
        Read(Card, 'read4', Kind::AsInteger, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Expect('read3', 'SADDLE');
        Observer.Expect('read4', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertRound_ThenAsIntegerComponent()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AssertRound, 3);
        Read(Card, 'read2', Kind::AsIntegerComponent, 3);
        Read(Card, 'read3', Kind::ValueComponent, 3);
        Read(Card, 'read4', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'ok');
        Observer.Expect('read2|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read2|code', 'Argument');
        Observer.Expect('read3', 'SADDLE');
        Observer.Expect('read4', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AsIntegerComponentFirst_ThenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Read(Card, 'read1', Kind::AsIntegerComponent, 3);
        Read(Card, 'read2', Kind::AssertRound, 3);
        Read(Card, 'read3', Kind::ValueRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read1|code', 'Argument');
        Observer.Expect('read2', 'ok');
        Observer.Expect('read3', '3');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertErrorFirstRound_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        asserterror Card.Lines.Round.AssertEquals(999);
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertErrorFirstComponent_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        asserterror Card.Lines."Component No.".AssertEquals('NONE');
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_AssertErrorFirstAsIntegerComponent_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        asserterror Observer.Observe('unexpected', Format(Card.Lines."Component No.".AsInteger(), 0, 9));
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read1|code', 'Argument');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_Assert_AssertErrorRound_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Card.Lines.Round.AssertEquals(5);
        asserterror Card.Lines.Round.AssertEquals(999);
        Observer.ObserveError('read2');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_ErrorBetweenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Card.Lines.Round.AssertEquals(5);
        asserterror Error('between the reads');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertErrorFirstRound_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        asserterror Card.Lines.Round.AssertEquals(999);
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertErrorFirstComponent_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        asserterror Card.Lines."Component No.".AssertEquals('NONE');
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_AssertErrorFirstAsIntegerComponent_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        asserterror Observer.Observe('unexpected', Format(Card.Lines."Component No.".AsInteger(), 0, 9));
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read1|code', 'Argument');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_Assert_AssertErrorRound_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Card.Lines.Round.AssertEquals(3);
        asserterror Card.Lines.Round.AssertEquals(999);
        Observer.ObserveError('read2');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_ErrorBetweenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Card.Lines.Round.AssertEquals(3);
        asserterror Error('between the reads');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertErrorFirstRound_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        asserterror Card.Lines.Round.AssertEquals(999);
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertErrorFirstComponent_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        asserterror Card.Lines."Component No.".AssertEquals('NONE');
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_AssertErrorFirstAsIntegerComponent_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        asserterror Observer.Observe('unexpected', Format(Card.Lines."Component No.".AsInteger(), 0, 9));
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read1|code', 'Argument');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_Assert_AssertErrorRound_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Card.Lines.Round.AssertEquals(5);
        asserterror Card.Lines.Round.AssertEquals(999);
        Observer.ObserveError('read2');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''5''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_ErrorBetweenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Card.Lines.Round.AssertEquals(5);
        asserterror Error('between the reads');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertErrorFirstRound_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        asserterror Card.Lines.Round.AssertEquals(999);
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertErrorFirstComponent_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        asserterror Card.Lines."Component No.".AssertEquals('NONE');
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'AssertEquals for Field: Component No. Expected = ''NONE'', Actual = ''SADDLE''');
        Observer.Expect('read1|code', 'TestAssertEquals');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_AssertErrorFirstAsIntegerComponent_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        asserterror Observer.Observe('unexpected', Format(Card.Lines."Component No.".AsInteger(), 0, 9));
        Observer.ObserveError('read1');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1|text', 'Invalid Conversion. Source: String, Destination: NavInteger.');
        Observer.Expect('read1|code', 'Argument');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_Assert_AssertErrorRound_ThenDirectReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Card.Lines.Round.AssertEquals(3);
        asserterror Card.Lines.Round.AssertEquals(999);
        Observer.ObserveError('read2');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Lines."Component No.".AssertEquals('SADDLE');
        Observer.Observe('readAssertComponent', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read2|text', 'AssertEquals for Field: Round Expected = ''999'', Actual = ''3''');
        Observer.Expect('read2|code', 'TestAssertEquals');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Expect('readAssertComponent', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_ErrorBetweenReads()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Card.Lines.Round.AssertEquals(3);
        asserterror Error('between the reads');
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_ValueComponentFirst_ThenAssertsAndValue()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Observer.Observe('read1', Card.Lines."Component No.".Value());
        Read(Card, 'assertComponent', Kind::AssertComponent, 5);
        Read(Card, 'assertRound', Kind::AssertRound, 5);
        Read(Card, 'value', Kind::ValueRound, 5);
        Read(Card, 'component', Kind::ValueComponent, 5);
        Read(Card, 'asInteger', Kind::AsInteger, 5);
        Read(Card, 'assertAgain', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'SADDLE');
        Observer.Expect('assertComponent', 'ok');
        Observer.Expect('assertRound', 'ok');
        Observer.Expect('value', '5');
        Observer.Expect('component', 'SADDLE');
        Observer.Expect('asInteger', '5');
        Observer.Expect('assertAgain', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_ValueRoundFirst_ThenAssertsAndValue()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Observer.Observe('read1', Card.Lines.Round.Value());
        Read(Card, 'assertComponent', Kind::AssertComponent, 5);
        Read(Card, 'assertRound', Kind::AssertRound, 5);
        Read(Card, 'value', Kind::ValueRound, 5);
        Read(Card, 'component', Kind::ValueComponent, 5);
        Read(Card, 'asInteger', Kind::AsInteger, 5);
        Read(Card, 'assertAgain', Kind::AssertRound, 5);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '5');
        Observer.Expect('assertComponent', 'ok');
        Observer.Expect('assertRound', 'ok');
        Observer.Expect('value', '5');
        Observer.Expect('component', 'SADDLE');
        Observer.Expect('asInteger', '5');
        Observer.Expect('assertAgain', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_ValueComponentFirst_ThenAssertsAndValue()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Observer.Observe('read1', Card.Lines."Component No.".Value());
        Read(Card, 'assertComponent', Kind::AssertComponent, 3);
        Read(Card, 'assertRound', Kind::AssertRound, 3);
        Read(Card, 'value', Kind::ValueRound, 3);
        Read(Card, 'component', Kind::ValueComponent, 3);
        Read(Card, 'asInteger', Kind::AsInteger, 3);
        Read(Card, 'assertAgain', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', 'SADDLE');
        Observer.Expect('assertComponent', 'ok');
        Observer.Expect('assertRound', 'ok');
        Observer.Expect('value', '3');
        Observer.Expect('component', 'SADDLE');
        Observer.Expect('asInteger', '3');
        Observer.Expect('assertAgain', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_ValueRoundFirst_ThenAssertsAndValue()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Observer.Observe('read1', Card.Lines.Round.Value());
        Read(Card, 'assertComponent', Kind::AssertComponent, 3);
        Read(Card, 'assertRound', Kind::AssertRound, 3);
        Read(Card, 'value', Kind::ValueRound, 3);
        Read(Card, 'component', Kind::ValueComponent, 3);
        Read(Card, 'asInteger', Kind::AsInteger, 3);
        Read(Card, 'assertAgain', Kind::AssertRound, 3);
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('read1', '3');
        Observer.Expect('assertComponent', 'ok');
        Observer.Expect('assertRound', 'ok');
        Observer.Expect('value', '3');
        Observer.Expect('component', 'SADDLE');
        Observer.Expect('asInteger', '3');
        Observer.Expect('assertAgain', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Action_CommitBetweenAsserts()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Card.UpdateLines.Invoke();
        Card.Lines.Round.AssertEquals(5);
        Commit();
        Card.Lines.Round.AssertEquals(5);
        Commit();
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_GoToRecord_CommitBetweenAsserts()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, true);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Card.Lines.Round.AssertEquals(3);
        Commit();
        Card.Lines.Round.AssertEquals(3);
        Commit();
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Action_CommitBetweenAsserts()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Card.UpdateLines.Invoke();
        Card.Lines.Round.AssertEquals(5);
        Commit();
        Card.Lines.Round.AssertEquals(5);
        Commit();
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(5);
        Observer.Observe('readAssert', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('readValue', '5');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '5');
        Observer.Expect('readAssert', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_GoToRecord_CommitBetweenAsserts()
    var
        Card: TestPage "LT PFU Round Card";
    begin
        Initialize();
        Open(Card, false);
        Host.Get('KIT');
        Card.GoToRecord(Host);
        Card.Lines.Round.AssertEquals(3);
        Commit();
        Card.Lines.Round.AssertEquals(3);
        Commit();
        Observer.Observe('readValue', Card.Lines.Round.Value());
        Observer.Observe('readComponent', Card.Lines."Component No.".Value());
        Observer.Observe('readAsInteger', Format(Card.Lines.Round.AsInteger(), 0, 9));
        Card.Lines.Round.AssertEquals(3);
        Observer.Observe('readAssert', 'ok');
        Card.Close();
        Observer.Expect('found', 'true');
        Observer.Expect('readValue', '3');
        Observer.Expect('readComponent', 'SADDLE');
        Observer.Expect('readAsInteger', '3');
        Observer.Expect('readAssert', 'ok');
        Observer.Verify();
    end;
}
