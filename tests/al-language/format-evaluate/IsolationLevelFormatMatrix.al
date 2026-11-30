// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-integer-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolationlevel/isolationlevel-option
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 57560 and test codeunit 57561
// local object: table 57560 is a one-field table whose Record.ReadIsolation and RecordRef.ReadIsolation are read.
// Probe (al-runner issue 9685, the reporter's BC 28.4 repro: Format(Row.ReadIsolation, 0, 9) after
//   Row.ReadIsolation := IsolationLevel::ReadUncommitted answers ReadUncommitted): the whole Format matrix of IsolationLevel.
//   Area: every IsolationLevel value (Default, ReadUncommitted, ReadCommitted, RepeatableRead, UpdLock) x Format(V) without a
//   number, Format(V, 0, 0), Format(V, 0, 1), Format(V, 0, 2) and Format(V, 0, 9) x the source of the value: the enum literal,
//   a local IsolationLevel variable, Record.ReadIsolation after an assignment, and RecordRef.ReadIsolation after an
//   assignment. A cell is "<format none>|<0>|<1>|<2>|<9>".
//   With a length: Format(V, 5, 0), Format(V, 5, 2), Format(V, 5, 9), Format(V, -20, 9) and Format(V, 20, 9) of every value,
//   each in brackets so the padding shows.
//   Evaluate back: Evaluate(V, Text) with each member name, each lower-case member name, each ordinal 0..4, and with the text
//   Format(V, 0, 9) gives (round trip); Evaluate(V, Text, 9) with each member name and each ordinal. Each Evaluate runs in a
//   TryFunction and records "ok: <Format(V, 0, 9)>" or the error text and code (ObserveError).
//   Already pinned elsewhere, kept here so the matrix is whole: AxFormatOption.al IsolationLevel_Format (ReadUncommitted
//   none/1/2/9, Default 2/9, the other three 2), PnAPlatformOptions.al IsolationLevel_Members (0/1/2 of four values),
//   P92ReadIsolation.al (RecordRef.ReadIsolation, Format without a number).
//   Facts (measured by the CI run of the observing commit, the same on BC 27.5, 28.5 and 29.0): every Format, with no
//   number and with 0, 1, 2 and 9, gives the member name (Default, ReadUncommitted, ReadCommitted, RepeatableRead,
//   UpdLock), the same from the literal, a variable, Record.ReadIsolation and RecordRef.ReadIsolation. Length 5 cuts the
//   name, length 20 pads it with blanks on the right, length -20 gives the name without padding. Every Evaluate (names,
//   lower-case names, ordinals 0..4, the round trip, and format 9 with names and ordinals) succeeds with that member.
// BC versions: 27, 28, 29 by CI
table 57560 "FE Iso Format Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Integer) { }
    }

    keys { key(PK; "Key") { Clustered = true; } }
}

codeunit 57561 "FE Iso Format Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure All(V: IsolationLevel): Text
    begin
        exit(Format(V) + '|' + Format(V, 0, 0) + '|' + Format(V, 0, 1) + '|' + Format(V, 0, 2) + '|' + Format(V, 0, 9));
    end;

    local procedure Members(var Values: List of [Integer])
    begin
        Values.Add(0);
        Values.Add(1);
        Values.Add(2);
        Values.Add(3);
        Values.Add(4);
    end;

    local procedure Level(Ordinal: Integer): IsolationLevel
    begin
        case Ordinal of
            0:
                exit(IsolationLevel::Default);
            1:
                exit(IsolationLevel::ReadUncommitted);
            2:
                exit(IsolationLevel::ReadCommitted);
            3:
                exit(IsolationLevel::RepeatableRead);
            4:
                exit(IsolationLevel::UpdLock);
        end;
    end;

    [Test]
    procedure Literal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Default', Format(IsolationLevel::Default) + '|' + Format(IsolationLevel::Default, 0, 0) + '|' + Format(IsolationLevel::Default, 0, 1) + '|' + Format(IsolationLevel::Default, 0, 2) + '|' + Format(IsolationLevel::Default, 0, 9));
        Observer.Observe('ReadUncommitted', Format(IsolationLevel::ReadUncommitted) + '|' + Format(IsolationLevel::ReadUncommitted, 0, 0) + '|' + Format(IsolationLevel::ReadUncommitted, 0, 1) + '|' + Format(IsolationLevel::ReadUncommitted, 0, 2) + '|' + Format(IsolationLevel::ReadUncommitted, 0, 9));
        Observer.Observe('ReadCommitted', Format(IsolationLevel::ReadCommitted) + '|' + Format(IsolationLevel::ReadCommitted, 0, 0) + '|' + Format(IsolationLevel::ReadCommitted, 0, 1) + '|' + Format(IsolationLevel::ReadCommitted, 0, 2) + '|' + Format(IsolationLevel::ReadCommitted, 0, 9));
        Observer.Observe('RepeatableRead', Format(IsolationLevel::RepeatableRead) + '|' + Format(IsolationLevel::RepeatableRead, 0, 0) + '|' + Format(IsolationLevel::RepeatableRead, 0, 1) + '|' + Format(IsolationLevel::RepeatableRead, 0, 2) + '|' + Format(IsolationLevel::RepeatableRead, 0, 9));
        Observer.Observe('UpdLock', Format(IsolationLevel::UpdLock) + '|' + Format(IsolationLevel::UpdLock, 0, 0) + '|' + Format(IsolationLevel::UpdLock, 0, 1) + '|' + Format(IsolationLevel::UpdLock, 0, 2) + '|' + Format(IsolationLevel::UpdLock, 0, 9));
        Observer.Expect('Default', 'Default|Default|Default|Default|Default');
        Observer.Expect('ReadUncommitted', 'ReadUncommitted|ReadUncommitted|ReadUncommitted|ReadUncommitted|ReadUncommitted');
        Observer.Expect('ReadCommitted', 'ReadCommitted|ReadCommitted|ReadCommitted|ReadCommitted|ReadCommitted');
        Observer.Expect('RepeatableRead', 'RepeatableRead|RepeatableRead|RepeatableRead|RepeatableRead|RepeatableRead');
        Observer.Expect('UpdLock', 'UpdLock|UpdLock|UpdLock|UpdLock|UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure Variable()
    var
        Observer: Codeunit "Probe Observer";
        Values: List of [Integer];
        V: IsolationLevel;
        O: Integer;
    begin
        Members(Values);
        foreach O in Values do begin
            V := Level(O);
            Observer.Observe('var-' + Format(O), All(V));
        end;
        Observer.Expect('var-0', 'Default|Default|Default|Default|Default');
        Observer.Expect('var-1', 'ReadUncommitted|ReadUncommitted|ReadUncommitted|ReadUncommitted|ReadUncommitted');
        Observer.Expect('var-2', 'ReadCommitted|ReadCommitted|ReadCommitted|ReadCommitted|ReadCommitted');
        Observer.Expect('var-3', 'RepeatableRead|RepeatableRead|RepeatableRead|RepeatableRead|RepeatableRead');
        Observer.Expect('var-4', 'UpdLock|UpdLock|UpdLock|UpdLock|UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordReadIsolation()
    var
        Observer: Codeunit "Probe Observer";
        Values: List of [Integer];
        Row: Record "FE Iso Format Row";
        O: Integer;
    begin
        Members(Values);
        foreach O in Values do begin
            Row.ReadIsolation := Level(O);
            Observer.Observe('rec-' + Format(O), Format(Row.ReadIsolation) + '|' + Format(Row.ReadIsolation, 0, 0) + '|' + Format(Row.ReadIsolation, 0, 1) + '|' + Format(Row.ReadIsolation, 0, 2) + '|' + Format(Row.ReadIsolation, 0, 9));
        end;
        Observer.Expect('rec-0', 'Default|Default|Default|Default|Default');
        Observer.Expect('rec-1', 'ReadUncommitted|ReadUncommitted|ReadUncommitted|ReadUncommitted|ReadUncommitted');
        Observer.Expect('rec-2', 'ReadCommitted|ReadCommitted|ReadCommitted|ReadCommitted|ReadCommitted');
        Observer.Expect('rec-3', 'RepeatableRead|RepeatableRead|RepeatableRead|RepeatableRead|RepeatableRead');
        Observer.Expect('rec-4', 'UpdLock|UpdLock|UpdLock|UpdLock|UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefReadIsolation()
    var
        Observer: Codeunit "Probe Observer";
        Values: List of [Integer];
        RecRef: RecordRef;
        O: Integer;
    begin
        RecRef.Open(Database::"FE Iso Format Row");
        Members(Values);
        foreach O in Values do begin
            RecRef.ReadIsolation := Level(O);
            Observer.Observe('recref-' + Format(O), Format(RecRef.ReadIsolation) + '|' + Format(RecRef.ReadIsolation, 0, 0) + '|' + Format(RecRef.ReadIsolation, 0, 1) + '|' + Format(RecRef.ReadIsolation, 0, 2) + '|' + Format(RecRef.ReadIsolation, 0, 9));
        end;
        RecRef.Close();
        Observer.Expect('recref-0', 'Default|Default|Default|Default|Default');
        Observer.Expect('recref-1', 'ReadUncommitted|ReadUncommitted|ReadUncommitted|ReadUncommitted|ReadUncommitted');
        Observer.Expect('recref-2', 'ReadCommitted|ReadCommitted|ReadCommitted|ReadCommitted|ReadCommitted');
        Observer.Expect('recref-3', 'RepeatableRead|RepeatableRead|RepeatableRead|RepeatableRead|RepeatableRead');
        Observer.Expect('recref-4', 'UpdLock|UpdLock|UpdLock|UpdLock|UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure WithLength()
    var
        Observer: Codeunit "Probe Observer";
        Values: List of [Integer];
        V: IsolationLevel;
        O: Integer;
    begin
        Members(Values);
        foreach O in Values do begin
            V := Level(O);
            Observer.Observe('len-' + Format(O), '[' + Format(V, 5, 0) + '][' + Format(V, 5, 2) + '][' + Format(V, 5, 9) + '][' + Format(V, -20, 9) + '][' + Format(V, 20, 9) + ']');
        end;
        Observer.Expect('len-0', '[Defau][Defau][Defau][Default][Default             ]');
        Observer.Expect('len-1', '[ReadU][ReadU][ReadU][ReadUncommitted][ReadUncommitted     ]');
        Observer.Expect('len-2', '[ReadC][ReadC][ReadC][ReadCommitted][ReadCommitted       ]');
        Observer.Expect('len-3', '[Repea][Repea][Repea][RepeatableRead][RepeatableRead      ]');
        Observer.Expect('len-4', '[UpdLo][UpdLo][UpdLo][UpdLock][UpdLock             ]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEval(var V: IsolationLevel; Src: Text)
    begin
        Evaluate(V, Src);
    end;

    [TryFunction]
    local procedure TryEval9(var V: IsolationLevel; Src: Text)
    begin
        Evaluate(V, Src, 9);
    end;

    local procedure Eval(var Observer: Codeunit "Probe Observer"; Name: Text; Src: Text; Xml: Boolean)
    var
        V: IsolationLevel;
        Ok: Boolean;
    begin
        V := IsolationLevel::UpdLock;
        if Xml then
            Ok := TryEval9(V, Src)
        else
            Ok := TryEval(V, Src);
        if Ok then
            Observer.Observe(Name, 'ok: ' + Format(V, 0, 9))
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure EvaluateBack()
    var
        Observer: Codeunit "Probe Observer";
        Values: List of [Integer];
        O: Integer;
    begin
        Eval(Observer, 'name-Default', 'Default', false);
        Eval(Observer, 'name-ReadUncommitted', 'ReadUncommitted', false);
        Eval(Observer, 'name-ReadCommitted', 'ReadCommitted', false);
        Eval(Observer, 'name-RepeatableRead', 'RepeatableRead', false);
        Eval(Observer, 'name-UpdLock', 'UpdLock', false);
        Eval(Observer, 'lower-default', 'default', false);
        Eval(Observer, 'lower-readuncommitted', 'readuncommitted', false);
        Eval(Observer, 'lower-readcommitted', 'readcommitted', false);
        Eval(Observer, 'lower-repeatableread', 'repeatableread', false);
        Eval(Observer, 'lower-updlock', 'updlock', false);
        Members(Values);
        foreach O in Values do begin
            Eval(Observer, 'ordinal-' + Format(O), Format(O), false);
            Eval(Observer, 'roundtrip-' + Format(O), Format(Level(O), 0, 9), false);
            Eval(Observer, 'xml-ordinal-' + Format(O), Format(O), true);
        end;
        Eval(Observer, 'xml-name-Default', 'Default', true);
        Eval(Observer, 'xml-name-ReadUncommitted', 'ReadUncommitted', true);
        Eval(Observer, 'xml-name-ReadCommitted', 'ReadCommitted', true);
        Eval(Observer, 'xml-name-RepeatableRead', 'RepeatableRead', true);
        Eval(Observer, 'xml-name-UpdLock', 'UpdLock', true);
        Observer.Expect('name-Default', 'ok: Default');
        Observer.Expect('name-ReadUncommitted', 'ok: ReadUncommitted');
        Observer.Expect('name-ReadCommitted', 'ok: ReadCommitted');
        Observer.Expect('name-RepeatableRead', 'ok: RepeatableRead');
        Observer.Expect('name-UpdLock', 'ok: UpdLock');
        Observer.Expect('lower-default', 'ok: Default');
        Observer.Expect('lower-readuncommitted', 'ok: ReadUncommitted');
        Observer.Expect('lower-readcommitted', 'ok: ReadCommitted');
        Observer.Expect('lower-repeatableread', 'ok: RepeatableRead');
        Observer.Expect('lower-updlock', 'ok: UpdLock');
        Observer.Expect('ordinal-0', 'ok: Default');
        Observer.Expect('roundtrip-0', 'ok: Default');
        Observer.Expect('xml-ordinal-0', 'ok: Default');
        Observer.Expect('ordinal-1', 'ok: ReadUncommitted');
        Observer.Expect('roundtrip-1', 'ok: ReadUncommitted');
        Observer.Expect('xml-ordinal-1', 'ok: ReadUncommitted');
        Observer.Expect('ordinal-2', 'ok: ReadCommitted');
        Observer.Expect('roundtrip-2', 'ok: ReadCommitted');
        Observer.Expect('xml-ordinal-2', 'ok: ReadCommitted');
        Observer.Expect('ordinal-3', 'ok: RepeatableRead');
        Observer.Expect('roundtrip-3', 'ok: RepeatableRead');
        Observer.Expect('xml-ordinal-3', 'ok: RepeatableRead');
        Observer.Expect('ordinal-4', 'ok: UpdLock');
        Observer.Expect('roundtrip-4', 'ok: UpdLock');
        Observer.Expect('xml-ordinal-4', 'ok: UpdLock');
        Observer.Expect('xml-name-Default', 'ok: Default');
        Observer.Expect('xml-name-ReadUncommitted', 'ok: ReadUncommitted');
        Observer.Expect('xml-name-ReadCommitted', 'ok: ReadCommitted');
        Observer.Expect('xml-name-RepeatableRead', 'ok: RepeatableRead');
        Observer.Expect('xml-name-UpdLock', 'ok: UpdLock');
        Observer.Verify();
    end;
}
