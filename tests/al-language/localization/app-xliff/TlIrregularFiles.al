// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 79969 "TLIR XA Row" and its it-IT and sv-SE translation files of AL Language XApp A.
// Probe: forms in a translation file that a generated file lacks. Of the units with one id, the first that gives a text
// stands: a unit without a <target>, with an empty one or with translate="no" is passed over. In a <target> with <g>, <x>
// or a comment, the text outside these is cut at each of them and the last piece that is not all white space is the target;
// with none, the unit gives no text. CDATA and the text around it are one piece. Only the first <file> element is read, also
// when it is self-closed. Of the <target> elements of one unit only the first is read, also when it gives no text, and a
// <target> inside <alt-trans> is not read.
// Values: measured on a local BC 28 series, minor 5, with standalone apps under GlobalLanguage 1031
// and 1036; not pinned by a CI run
// on this pull request.

codeunit 60386 "TlIrregular Files"
{
    Subtype = Test;

    [Test]
    procedure RepeatedId_FirstWithText()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLIR XA Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1040);
        Observer.Observe('notarget', R.FieldCaption(NoTarget));
        Observer.Observe('selfclosed', R.FieldCaption(SelfClosed));
        Observer.Observe('emptytg', R.FieldCaption(EmptyTg));
        Observer.Observe('transno', R.FieldCaption(TransNo));
        Observer.Observe('secondnone', R.FieldCaption(SecondNone));
        GlobalLanguage(Saved);
        Observer.Expect('notarget', 'NoTarget SECOND');
        Observer.Expect('selfclosed', 'SelfClosed SECOND');
        Observer.Expect('emptytg', 'EmptyTg SECOND');
        Observer.Expect('transno', 'TransNo SECOND');
        Observer.Expect('secondnone', 'SecondNone FIRST');
        Observer.Verify();
    end;

    [Test]
    procedure MarkupInTarget_LastPiece()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLIR XA Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1040);
        Observer.Observe('endel', R.FieldCaption(EndEl));
        Observer.Observe('startel', R.FieldCaption(StartEl));
        Observer.Observe('onlyel', R.FieldCaption(OnlyEl));
        Observer.Observe('selfmid', R.FieldCaption(SelfMid));
        Observer.Observe('selfend', R.FieldCaption(SelfEnd));
        Observer.Observe('twoel', R.FieldCaption(TwoEl));
        Observer.Observe('nested', R.FieldCaption(Nested));
        Observer.Observe('comment', R.FieldCaption(Comment));
        Observer.Observe('cdata', R.FieldCaption(Cdata));
        Observer.Observe('space', R.FieldCaption(Space));
        GlobalLanguage(Saved);
        Observer.Expect('endel', 'eA ');
        Observer.Expect('startel', ' sC');
        Observer.Expect('onlyel', 'OnlyEl source');
        Observer.Expect('selfmid', ' mC');
        Observer.Expect('selfend', 'nA ');
        Observer.Expect('twoel', 'tE');
        Observer.Expect('nested', ' nE');
        Observer.Expect('comment', ' cB');
        Observer.Expect('cdata', 'dA dB dC');
        Observer.Expect('space', 'pA');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFile_NotRead()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLIR XA Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1040);
        Observer.Observe('first_file', R.FieldCaption(FirstFile));
        Observer.Observe('second_file', R.FieldCaption(SecondFile));
        Observer.Observe('no_language_file', R.FieldCaption(NoLanguageFile));
        GlobalLanguage(Saved);
        Observer.Expect('first_file', 'FirstFile translated');
        Observer.Expect('second_file', 'SecondFile source');
        Observer.Expect('no_language_file', 'NoLanguageFile source');
        Observer.Verify();
    end;

    [Test]
    procedure TargetsOfOneUnit_FirstRead()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLIR XA Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1040);
        Observer.Observe('twotargets', R.FieldCaption(TwoTargets));
        Observer.Observe('emptythentarget', R.FieldCaption(EmptyThenTarget));
        Observer.Observe('selfclosedthentarget', R.FieldCaption(SelfClosedThenTarget));
        Observer.Observe('targetthenempty', R.FieldCaption(TargetThenEmpty));
        Observer.Observe('altafter', R.FieldCaption(AltAfter));
        Observer.Observe('altbefore', R.FieldCaption(AltBefore));
        Observer.Observe('altonly', R.FieldCaption(AltOnly));
        Observer.Observe('altafterempty', R.FieldCaption(AltAfterEmpty));
        Observer.Observe('altbeforeempty', R.FieldCaption(AltBeforeEmpty));
        Observer.Observe('altafterselfclosed', R.FieldCaption(AltAfterSelfClosed));
        Observer.Observe('altwithsource', R.FieldCaption(AltWithSource));
        GlobalLanguage(Saved);
        Observer.Expect('twotargets', 't1');
        Observer.Expect('emptythentarget', 'EmptyThenTarget source');
        Observer.Expect('selfclosedthentarget', 'SelfClosedThenTarget source');
        Observer.Expect('targetthenempty', 't1');
        Observer.Expect('altafter', 'own');
        Observer.Expect('altbefore', 'own');
        Observer.Expect('altonly', 'AltOnly source');
        Observer.Expect('altafterempty', 'AltAfterEmpty source');
        Observer.Expect('altbeforeempty', 'AltBeforeEmpty source');
        Observer.Expect('altafterselfclosed', 'AltAfterSelfClosed source');
        Observer.Expect('altwithsource', 'own');
        Observer.Verify();
    end;

    [Test]
    procedure SelfClosedFile_NothingAfter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLIR XA Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1053);
        Observer.Observe('after', R.FieldCaption(AfterSelfClosedFile));
        GlobalLanguage(Saved);
        Observer.Expect('after', 'AfterSelfClosedFile source');
        Observer.Verify();
    end;
}
