// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-singleinstance-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 12170): what the two runs of OnRun of a test codeunit find in a SingleInstance codeunit that earlier
//   test codeunits wrote to, under "Test Runner - Isol. Codeunit" (130450). It runs OnRun once when it lists the tests and once
//   in the test run. Five writers (A, B and F without RequiredTestIsolation, D and E with Disabled) add '<letter>o' in OnRun and
//   '<letter>t' in a test; then a reader.
// singleinstance-shared-on-purpose: what one test codeunit leaves in "LT IRR Held State" for the next one is what is measured.
// BC behavior (BC 28.5):
//   - The first runs of all codeunits share one session, before any test: each finds what the first runs before it added, and
//     neither what the tests added nor the manual binding a test made.
//   - The second run finds what the test run so far left: the second runs and the tests of the earlier codeunits, the temporary
//     rows and the manual binding.
//   - The rows of the first runs stay for the reader, those of the second runs do not.
//   - A number sequence of the first run counts both runs. One that only the second run creates is gone after the codeunit:
//     E and F each create it and take number 1, the reader does not find it.
// Not measured: another test runner; a writer whose OnRun raises an error.
// The last codeunit removes the keys and the rows; the number sequences of the first runs stay.
// Object ids 90009-90018.
// BC versions: 28.5

table 90009 "LT IRR Held Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Seen; Text[2000]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the state the writers hand on.
codeunit 90009 "LT IRR Held State"
{
    SingleInstance = true;

    var
        TempRow: Record "LT IRR Held Row" temporary;
        Listener: Codeunit "LT IRR Held Listener";
        Seen: Text;

    procedure Add(Step: Text)
    begin
        Seen += Step + ',';
    end;

    procedure View(): Text
    begin
        exit('[' + Seen + ']');
    end;

    procedure Has(Step: Text): Boolean
    begin
        exit(Seen.Contains(Step + ','));
    end;

    procedure AddTemporaryRow()
    begin
        TempRow.Id := TempRow.Count() + 1;
        TempRow.Insert();
    end;

    procedure TemporaryRows(): Integer
    begin
        exit(TempRow.Count());
    end;

    procedure BindListener()
    begin
        BindSubscription(Listener);
    end;
}

// local object: the manual subscriber that D's test binds.
codeunit 90010 "LT IRR Held Listener"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT IRR Held Work", OnAsk, '', false, false)]
    local procedure Hear(var Heard: Integer)
    begin
        Heard += 1;
    end;
}

// local object: the OnRun of every writer, and the reads.
codeunit 90011 "LT IRR Held Work"
{
    [IntegrationEvent(false, false)]
    local procedure OnAsk(var Heard: Integer)
    begin
    end;

    procedure Write(P: Text[1])
    var
        Row: Record "LT IRR Held Row";
        State: Codeunit "LT IRR Held State";
        Txt: Text;
    begin
        Txt := P + ' ' + Now();
        if IsolatedStorage.Contains('ISRH-' + P, DataScope::Module) then
            Txt += ' key=found'
        else
            Txt += ' key=new';
        IsolatedStorage.Set('ISRH-' + P, 'v', DataScope::Module);
        Txt += ' own=' + Number('LTIRRHOWN' + P);
        if State.Has('Dt') then
            Txt += ' second=' + Number('LTIRRHSECOND');
        Row.Seen := CopyStr(Txt, 1, MaxStrLen(Row.Seen));
        Row.Insert();
        State.Add(P + 'o');
        State.AddTemporaryRow();
        Commit();
    end;

    procedure Now(): Text
    var
        State: Codeunit "LT IRR Held State";
        Heard: Integer;
    begin
        OnAsk(Heard);
        exit('si=' + State.View() + ' temp=' + Format(State.TemporaryRows()) + ' heard=' + Format(Heard));
    end;

    procedure Rows(P: Text): Text
    var
        Row: Record "LT IRR Held Row";
        Txt: Text;
    begin
        Row.SetFilter(Seen, P + '*');
        if Row.FindSet() then
            repeat
                if Txt <> '' then
                    Txt += ' | ';
                Txt += Row.Seen;
            until Row.Next() = 0;
        exit(Txt);
    end;

    procedure CurrentNumber(Name: Text): Text
    begin
        if NumberSequence.Exists(Name) then
            exit(Format(NumberSequence.Current(Name)));
        exit('none');
    end;

    procedure Remove()
    var
        Row: Record "LT IRR Held Row";
        P: Text;
    begin
        foreach P in 'A,B,D,E,F'.Split(',') do
            if IsolatedStorage.Contains('ISRH-' + P, DataScope::Module) then
                IsolatedStorage.Delete('ISRH-' + P, DataScope::Module);
        Row.DeleteAll();
    end;

    local procedure Number(Name: Text): Text
    begin
        if not NumberSequence.Exists(Name) then
            NumberSequence.Insert(Name, 1, 1);
        exit(Format(NumberSequence.Next(Name)));
    end;
}

codeunit 90012 "LT IRR Held Writer A"
{
    Subtype = Test;

    trigger OnRun()
    var
        Work: Codeunit "LT IRR Held Work";
    begin
        Work.Write('A');
    end;

    [Test]
    procedure BothRunsOfTheFirstWriterFindNothing()
    var
        Work: Codeunit "LT IRR Held Work";
        State: Codeunit "LT IRR Held State";
        Observer: Codeunit "Probe Observer";
    begin
        State.Add('At');
        Observer.Observe('now', Work.Now());
        Observer.Expect('now', 'si=[Ao,At,] temp=1 heard=0');
        Observer.Observe('rows', Work.Rows('A'));
        Observer.Expect('rows', 'A si=[] temp=0 heard=0 key=new own=1 | A si=[] temp=0 heard=0 key=found own=2');
        Observer.Verify();
    end;
}

codeunit 90013 "LT IRR Held Writer B"
{
    Subtype = Test;

    trigger OnRun()
    var
        Work: Codeunit "LT IRR Held Work";
    begin
        Work.Write('B');
    end;

    [Test]
    procedure TheSecondRunFindsWhatTheTestBeforeAdded()
    var
        Work: Codeunit "LT IRR Held Work";
        State: Codeunit "LT IRR Held State";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('now', Work.Now());
        Observer.Expect('now', 'si=[Ao,At,Bo,] temp=2 heard=0');
        State.Add('Bt');
        Observer.Observe('rows', Work.Rows('B'));
        Observer.Expect('rows', 'B si=[Ao,] temp=1 heard=0 key=new own=1 | B si=[Ao,At,] temp=1 heard=0 key=found own=2');
        Observer.Verify();
    end;
}

codeunit 90014 "LT IRR Held Writer D"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Work: Codeunit "LT IRR Held Work";
    begin
        Work.Write('D');
    end;

    [Test]
    procedure DisabledWriterFindsTheSameAndBinds()
    var
        Work: Codeunit "LT IRR Held Work";
        State: Codeunit "LT IRR Held State";
        Observer: Codeunit "Probe Observer";
    begin
        State.Add('Dt');
        State.AddTemporaryRow();
        State.BindListener();
        Observer.Observe('now', Work.Now());
        Observer.Expect('now', 'si=[Ao,At,Bo,Bt,Do,Dt,] temp=4 heard=1');
        Observer.Observe('rows', Work.Rows('D'));
        Observer.Expect('rows', 'D si=[Ao,Bo,] temp=2 heard=0 key=new own=1 | D si=[Ao,At,Bo,Bt,] temp=2 heard=0 key=found own=2');
        Observer.Verify();
    end;
}

codeunit 90015 "LT IRR Held Writer E"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Work: Codeunit "LT IRR Held Work";
    begin
        Work.Write('E');
    end;

    [Test]
    procedure OnlyTheSecondRunHearsTheBinding()
    var
        Work: Codeunit "LT IRR Held Work";
        State: Codeunit "LT IRR Held State";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('now', Work.Now());
        Observer.Expect('now', 'si=[Ao,At,Bo,Bt,Do,Dt,Eo,] temp=5 heard=1');
        State.Add('Et');
        Observer.Observe('rows', Work.Rows('E'));
        Observer.Expect('rows', 'E si=[Ao,Bo,Do,] temp=3 heard=0 key=new own=1 | E si=[Ao,At,Bo,Bt,Do,Dt,] temp=4 heard=1 key=found own=2 second=1');
        Observer.Verify();
    end;
}

codeunit 90016 "LT IRR Held Writer F"
{
    Subtype = Test;

    trigger OnRun()
    var
        Work: Codeunit "LT IRR Held Work";
    begin
        Work.Write('F');
    end;

    [Test]
    procedure TheSequenceOfAnEarlierSecondRunIsMadeAgain()
    var
        Work: Codeunit "LT IRR Held Work";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('now', Work.Now());
        Observer.Expect('now', 'si=[Ao,At,Bo,Bt,Do,Dt,Eo,Et,Fo,] temp=6 heard=1');
        Observer.Observe('rows', Work.Rows('F'));
        Observer.Expect('rows', 'F si=[Ao,Bo,Do,Eo,] temp=4 heard=0 key=new own=1 | F si=[Ao,At,Bo,Bt,Do,Dt,Eo,Et,] temp=5 heard=1 key=found own=2 second=1');
        Observer.Verify();
    end;
}

codeunit 90017 "LT IRR Held Reader"
{
    Subtype = Test;

    [Test]
    procedure InstanceHoldsTheSecondRunsAndTheTests()
    var
        Work: Codeunit "LT IRR Held Work";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('now', Work.Now());
        Observer.Expect('now', 'si=[Ao,At,Bo,Bt,Do,Dt,Eo,Et,Fo,] temp=6 heard=1');
        Observer.Verify();
    end;

    [Test]
    procedure RowsOfTheFirstRunsStay()
    var
        Work: Codeunit "LT IRR Held Work";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('A', Work.Rows('A'));
        Observer.Expect('A', 'A si=[] temp=0 heard=0 key=new own=1');
        Observer.Observe('B', Work.Rows('B'));
        Observer.Expect('B', 'B si=[Ao,] temp=1 heard=0 key=new own=1');
        Observer.Observe('D', Work.Rows('D'));
        Observer.Expect('D', 'D si=[Ao,Bo,] temp=2 heard=0 key=new own=1');
        Observer.Observe('E', Work.Rows('E'));
        Observer.Expect('E', 'E si=[Ao,Bo,Do,] temp=3 heard=0 key=new own=1');
        Observer.Observe('F', Work.Rows('F'));
        Observer.Expect('F', 'F si=[Ao,Bo,Do,Eo,] temp=4 heard=0 key=new own=1');
        Observer.Verify();
    end;

    [Test]
    procedure OwnSequencesCountBothRuns()
    var
        Work: Codeunit "LT IRR Held Work";
        Observer: Codeunit "Probe Observer";
        P: Text;
    begin
        foreach P in 'A,B,D,E,F'.Split(',') do begin
            Observer.Observe(P, Work.CurrentNumber('LTIRRHOWN' + P));
            Observer.Expect(P, '2');
        end;
        Observer.Verify();
    end;

    [Test]
    procedure SequenceOfTheSecondRunIsGone()
    var
        Work: Codeunit "LT IRR Held Work";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('second', Work.CurrentNumber('LTIRRHSECOND'));
        Observer.Expect('second', 'none');
        Observer.Verify();
    end;
}

codeunit 90018 "LT IRR Held Cleanup"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure RemovesTheKeysAndTheRows()
    var
        Row: Record "LT IRR Held Row";
        Work: Codeunit "LT IRR Held Work";
        Observer: Codeunit "Probe Observer";
    begin
        Work.Remove();
        Observer.Observe('empty', Format(Row.IsEmpty(), 0, 9));
        Observer.Expect('empty', 'true');
        Observer.Verify();
    end;
}
