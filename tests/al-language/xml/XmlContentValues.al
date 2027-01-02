// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal; codeunit 73406
// Probe: every literal asserted below is what a local BC 28.5 service tier produced in a standalone app. Other BC versions are checked by the corpus CI matrix.
// A cell is named after the call. State(E) is: child nodes (T = text, E = element), their count, IsEmpty, attribute count, WriteTo without line breaks.

codeunit 73406 "LT XmT Content Values"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure AddFirst_ValueAndAttribute_StatementRaises()
    // CLAIM: AddFirst given a value and an attribute raises when it is a statement; a value right before the attribute is not added
    var
        E: XmlElement;
        X: XmlText;
        A: XmlAttribute;
        D: Date;
    begin
        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        asserterror E.AddFirst(D, A);
        Observer.ObserveError('DA empty stmt');
        Observer.Observe('DA empty stmt', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror E.AddFirst(D, A);
        Observer.ObserveError('DA text stmt');
        Observer.Observe('DA text stmt', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        asserterror E.AddFirst(A, D);
        Observer.ObserveError('AD empty stmt');
        Observer.Observe('AD empty stmt', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror E.AddFirst(A, D);
        Observer.ObserveError('AD text stmt');
        Observer.Observe('AD text stmt', State(E));

        Clear(E);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        asserterror E.AddFirst(0D, A);
        Observer.ObserveError('ZA empty stmt');
        Observer.Observe('ZA empty stmt', State(E));

        Clear(E);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror E.AddFirst(0D, A);
        Observer.ObserveError('ZA text stmt');
        Observer.Observe('ZA text stmt', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        asserterror E.AddFirst(XmlElement.Create('d'), D, A);
        Observer.ObserveError('EDA empty stmt');
        Observer.Observe('EDA empty stmt', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror E.AddFirst(XmlElement.Create('d'), D, A);
        Observer.ObserveError('EDA text stmt');
        Observer.Observe('EDA text stmt', State(E));

        Clear(E);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        asserterror E.AddFirst('', A);
        Observer.ObserveError('SA empty stmt');
        Observer.Observe('SA empty stmt', State(E));

        Clear(E);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror E.AddFirst('', A);
        Observer.ObserveError('SA text stmt');
        Observer.Observe('SA text stmt', State(E));

        Observer.Expect('DA empty stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('DA empty stmt|code', 'Argument');
        Observer.Expect('DA empty stmt', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('DA text stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('DA text stmt|code', 'Argument');
        Observer.Expect('DA text stmt', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('AD empty stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('AD empty stmt|code', 'Argument');
        Observer.Expect('AD empty stmt', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('AD text stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('AD text stmt|code', 'Argument');
        Observer.Expect('AD text stmt', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('ZA empty stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('ZA empty stmt|code', 'Argument');
        Observer.Expect('ZA empty stmt', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('ZA text stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('ZA text stmt|code', 'Argument');
        Observer.Expect('ZA text stmt', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('EDA empty stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('EDA empty stmt|code', 'Argument');
        Observer.Expect('EDA empty stmt', 'E[d] nodes=1 empty=false attrs=0 xml=<r><d /></r>');
        Observer.Expect('EDA text stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('EDA text stmt|code', 'Argument');
        Observer.Expect('EDA text stmt', 'E[d]T[x] nodes=2 empty=false attrs=0 xml=<r><d />x</r>');
        Observer.Expect('SA empty stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('SA empty stmt|code', 'Argument');
        Observer.Expect('SA empty stmt', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('SA text stmt|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('SA text stmt|code', 'Argument');
        Observer.Expect('SA text stmt', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Verify();
    end;

    [Test]
    procedure AddFirst_ValueAndAttribute_ResultUsedReturnsFalse()
    // CLAIM: AddFirst given a value and an attribute returns false when the result is used and leaves the same child nodes
    var
        E: XmlElement;
        X: XmlText;
        A: XmlAttribute;
        D: Date;
        Ok: Boolean;
    begin
        Clear(E);
        Ok := false;
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        Ok := E.AddFirst(D, A);
        Observer.Observe('DA empty used result', Format(Ok, 0, 9));
        Observer.Observe('DA empty used', State(E));

        Clear(E);
        Ok := false;
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Ok := E.AddFirst(D, A);
        Observer.Observe('DA text used result', Format(Ok, 0, 9));
        Observer.Observe('DA text used', State(E));

        Clear(E);
        Ok := false;
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        Ok := E.AddFirst(A, D);
        Observer.Observe('AD empty used result', Format(Ok, 0, 9));
        Observer.Observe('AD empty used', State(E));

        Clear(E);
        Ok := false;
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Ok := E.AddFirst(A, D);
        Observer.Observe('AD text used result', Format(Ok, 0, 9));
        Observer.Observe('AD text used', State(E));

        Clear(E);
        Ok := false;
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        Ok := E.AddFirst(0D, A);
        Observer.Observe('ZA empty used result', Format(Ok, 0, 9));
        Observer.Observe('ZA empty used', State(E));

        Clear(E);
        Ok := false;
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Ok := E.AddFirst(0D, A);
        Observer.Observe('ZA text used result', Format(Ok, 0, 9));
        Observer.Observe('ZA text used', State(E));

        Clear(E);
        Ok := false;
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        Ok := E.AddFirst(XmlElement.Create('d'), D, A);
        Observer.Observe('EDA empty used result', Format(Ok, 0, 9));
        Observer.Observe('EDA empty used', State(E));

        Clear(E);
        Ok := false;
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Ok := E.AddFirst(XmlElement.Create('d'), D, A);
        Observer.Observe('EDA text used result', Format(Ok, 0, 9));
        Observer.Observe('EDA text used', State(E));

        Clear(E);
        Ok := false;
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        Ok := E.AddFirst('', A);
        Observer.Observe('SA empty used result', Format(Ok, 0, 9));
        Observer.Observe('SA empty used', State(E));

        Clear(E);
        Ok := false;
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Ok := E.AddFirst('', A);
        Observer.Observe('SA text used result', Format(Ok, 0, 9));
        Observer.Observe('SA text used', State(E));

        Observer.Expect('DA empty used result', 'false');
        Observer.Expect('DA empty used', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('DA text used result', 'false');
        Observer.Expect('DA text used', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('AD empty used result', 'false');
        Observer.Expect('AD empty used', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('AD text used result', 'false');
        Observer.Expect('AD text used', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('ZA empty used result', 'false');
        Observer.Expect('ZA empty used', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('ZA text used result', 'false');
        Observer.Expect('ZA text used', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('EDA empty used result', 'false');
        Observer.Expect('EDA empty used', 'E[d] nodes=1 empty=false attrs=0 xml=<r><d /></r>');
        Observer.Expect('EDA text used result', 'false');
        Observer.Expect('EDA text used', 'E[d]T[x] nodes=2 empty=false attrs=0 xml=<r><d />x</r>');
        Observer.Expect('SA empty used result', 'false');
        Observer.Expect('SA empty used', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('SA text used result', 'false');
        Observer.Expect('SA text used', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Verify();
    end;

    [Test]
    procedure ReplaceWith_EmptyValueOfOnlyChild_LeavesEmptyContent()
    // CLAIM: ReplaceWith with 0D or an empty string of an only child of any kind leaves an element that is not empty and has no child nodes
    var
        E: XmlElement;
        C: XmlElement;
        TN: XmlText;
        CD: XmlCData;
        CM: XmlComment;
        PI: XmlProcessingInstruction;
    begin
        Clear(E);
        E := XmlElement.Create('r');
        CD := XmlCData.Create('q');
        E.Add(CD);
        CD.ReplaceWith(0D);
        Observer.Observe('CData zero', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        CD := XmlCData.Create('q');
        E.Add(CD);
        CD.ReplaceWith('');
        Observer.Observe('CData emptystr', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        CM := XmlComment.Create('q');
        E.Add(CM);
        CM.ReplaceWith(0D);
        Observer.Observe('Comment zero', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        CM := XmlComment.Create('q');
        E.Add(CM);
        CM.ReplaceWith('');
        Observer.Observe('Comment emptystr', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        PI := XmlProcessingInstruction.Create('p', 'q');
        E.Add(PI);
        PI.ReplaceWith(0D);
        Observer.Observe('PI zero', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        PI := XmlProcessingInstruction.Create('p', 'q');
        E.Add(PI);
        PI.ReplaceWith('');
        Observer.Observe('PI emptystr', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        TN := XmlText.Create('q');
        E.Add(TN);
        TN.ReplaceWith(0D);
        Observer.Observe('Text zero', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        TN := XmlText.Create('q');
        E.Add(TN);
        TN.ReplaceWith('');
        Observer.Observe('Text emptystr', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        C := XmlElement.Create('q');
        E.Add(C);
        C.ReplaceWith(0D);
        Observer.Observe('Elem zero', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        C := XmlElement.Create('q');
        E.Add(C);
        C.ReplaceWith('');
        Observer.Observe('Elem emptystr', State(E));

        Observer.Expect('CData zero', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('CData emptystr', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('Comment zero', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('Comment emptystr', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('PI zero', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('PI emptystr', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('Text zero', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('Text emptystr', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('Elem zero', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Expect('Elem emptystr', ' nodes=0 empty=false attrs=0 xml=<r></r>');
        Observer.Verify();
    end;

    [Test]
    procedure SiblingCall_ElementReceiver_WrittenBeforeTheError()
    // CLAIM: what a sibling call on an element behind a text node has written when it raises for an attribute or a document type
    var
        E: XmlElement;
        C: XmlElement;
        X: XmlText;
        A: XmlAttribute;
        D: Date;
    begin
        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.AddBeforeSelf(D, XmlElement.Create('d'), A);
        Observer.ObserveError('elem AddBeforeSelf DEA');
        Observer.Observe('elem AddBeforeSelf DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.AddBeforeSelf(XmlElement.Create('d'), D, A);
        Observer.ObserveError('elem AddBeforeSelf EDA');
        Observer.Observe('elem AddBeforeSelf EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.AddBeforeSelf(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('elem AddBeforeSelf DDT');
        Observer.Observe('elem AddBeforeSelf DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.AddAfterSelf(D, XmlElement.Create('d'), A);
        Observer.ObserveError('elem AddAfterSelf DEA');
        Observer.Observe('elem AddAfterSelf DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.AddAfterSelf(XmlElement.Create('d'), D, A);
        Observer.ObserveError('elem AddAfterSelf EDA');
        Observer.Observe('elem AddAfterSelf EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.AddAfterSelf(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('elem AddAfterSelf DDT');
        Observer.Observe('elem AddAfterSelf DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.ReplaceWith(D, XmlElement.Create('d'), A);
        Observer.ObserveError('elem ReplaceWith DEA');
        Observer.Observe('elem ReplaceWith DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.ReplaceWith(XmlElement.Create('d'), D, A);
        Observer.ObserveError('elem ReplaceWith EDA');
        Observer.Observe('elem ReplaceWith EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.ReplaceWith(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('elem ReplaceWith DDT');
        Observer.Observe('elem ReplaceWith DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        C := XmlElement.Create('c');
        E.Add(C);
        asserterror C.ReplaceWith(D, A);
        Observer.ObserveError('elem ReplaceWith DA');
        Observer.Observe('elem ReplaceWith DA', State(E));

        Observer.Expect('elem AddBeforeSelf DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem AddBeforeSelf DEA|code', 'Argument');
        Observer.Expect('elem AddBeforeSelf DEA', 'T[x2026-03-05]E[d]E[c] nodes=3 empty=false attrs=0 xml=<r>x2026-03-05<d /><c /></r>');
        Observer.Expect('elem AddBeforeSelf EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem AddBeforeSelf EDA|code', 'Argument');
        Observer.Expect('elem AddBeforeSelf EDA', 'T[x]E[d]E[c] nodes=3 empty=false attrs=0 xml=<r>x<d /><c /></r>');
        Observer.Expect('elem AddBeforeSelf DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem AddBeforeSelf DDT|code', 'Argument');
        Observer.Expect('elem AddBeforeSelf DDT', 'T[x]E[c] nodes=2 empty=false attrs=0 xml=<r>x<c /></r>');
        Observer.Expect('elem AddAfterSelf DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem AddAfterSelf DEA|code', 'Argument');
        Observer.Expect('elem AddAfterSelf DEA', 'T[x]E[c]T[2026-03-05]E[d] nodes=4 empty=false attrs=0 xml=<r>x<c />2026-03-05<d /></r>');
        Observer.Expect('elem AddAfterSelf EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem AddAfterSelf EDA|code', 'Argument');
        Observer.Expect('elem AddAfterSelf EDA', 'T[x]E[c]E[d] nodes=3 empty=false attrs=0 xml=<r>x<c /><d /></r>');
        Observer.Expect('elem AddAfterSelf DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem AddAfterSelf DDT|code', 'Argument');
        Observer.Expect('elem AddAfterSelf DDT', 'T[x]E[c] nodes=2 empty=false attrs=0 xml=<r>x<c /></r>');
        Observer.Expect('elem ReplaceWith DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem ReplaceWith DEA|code', 'Argument');
        Observer.Expect('elem ReplaceWith DEA', 'T[x2026-03-05]E[d] nodes=2 empty=false attrs=0 xml=<r>x2026-03-05<d /></r>');
        Observer.Expect('elem ReplaceWith EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem ReplaceWith EDA|code', 'Argument');
        Observer.Expect('elem ReplaceWith EDA', 'T[x]E[d] nodes=2 empty=false attrs=0 xml=<r>x<d /></r>');
        Observer.Expect('elem ReplaceWith DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem ReplaceWith DDT|code', 'Argument');
        Observer.Expect('elem ReplaceWith DDT', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('elem ReplaceWith DA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem ReplaceWith DA|code', 'Argument');
        Observer.Expect('elem ReplaceWith DA', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Verify();
    end;

    [Test]
    procedure SiblingCall_TextReceiverBehindText_WrittenBeforeTheError()
    // CLAIM: what a sibling call on a text node behind a text node has written when it raises
    var
        E: XmlElement;
        X: XmlText;
        Z: XmlText;
        A: XmlAttribute;
        D: Date;
    begin
        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.AddBeforeSelf(D, XmlElement.Create('d'), A);
        Observer.ObserveError('textz AddBeforeSelf DEA');
        Observer.Observe('textz AddBeforeSelf DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.AddBeforeSelf(XmlElement.Create('d'), D, A);
        Observer.ObserveError('textz AddBeforeSelf EDA');
        Observer.Observe('textz AddBeforeSelf EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.AddBeforeSelf(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('textz AddBeforeSelf DDT');
        Observer.Observe('textz AddBeforeSelf DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.AddAfterSelf(D, XmlElement.Create('d'), A);
        Observer.ObserveError('textz AddAfterSelf DEA');
        Observer.Observe('textz AddAfterSelf DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.AddAfterSelf(XmlElement.Create('d'), D, A);
        Observer.ObserveError('textz AddAfterSelf EDA');
        Observer.Observe('textz AddAfterSelf EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.AddAfterSelf(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('textz AddAfterSelf DDT');
        Observer.Observe('textz AddAfterSelf DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.ReplaceWith(D, XmlElement.Create('d'), A);
        Observer.ObserveError('textz ReplaceWith DEA');
        Observer.Observe('textz ReplaceWith DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.ReplaceWith(XmlElement.Create('d'), D, A);
        Observer.ObserveError('textz ReplaceWith EDA');
        Observer.Observe('textz ReplaceWith EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.ReplaceWith(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('textz ReplaceWith DDT');
        Observer.Observe('textz ReplaceWith DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        asserterror Z.ReplaceWith(D, A);
        Observer.ObserveError('textz ReplaceWith DA');
        Observer.Observe('textz ReplaceWith DA', State(E));

        Observer.Expect('textz AddBeforeSelf DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz AddBeforeSelf DEA|code', 'Argument');
        Observer.Expect('textz AddBeforeSelf DEA', 'T[x2026-03-05]E[d]T[z] nodes=3 empty=false attrs=0 xml=<r>x2026-03-05<d />z</r>');
        Observer.Expect('textz AddBeforeSelf EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz AddBeforeSelf EDA|code', 'Argument');
        Observer.Expect('textz AddBeforeSelf EDA', 'T[x]E[d]T[z] nodes=3 empty=false attrs=0 xml=<r>x<d />z</r>');
        Observer.Expect('textz AddBeforeSelf DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz AddBeforeSelf DDT|code', 'Argument');
        Observer.Expect('textz AddBeforeSelf DDT', 'T[x]T[z] nodes=2 empty=false attrs=0 xml=<r>xz</r>');
        Observer.Expect('textz AddAfterSelf DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz AddAfterSelf DEA|code', 'Argument');
        Observer.Expect('textz AddAfterSelf DEA', 'T[x]T[z2026-03-05]E[d] nodes=3 empty=false attrs=0 xml=<r>xz2026-03-05<d /></r>');
        Observer.Expect('textz AddAfterSelf EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz AddAfterSelf EDA|code', 'Argument');
        Observer.Expect('textz AddAfterSelf EDA', 'T[x]T[z]E[d] nodes=3 empty=false attrs=0 xml=<r>xz<d /></r>');
        Observer.Expect('textz AddAfterSelf DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz AddAfterSelf DDT|code', 'Argument');
        Observer.Expect('textz AddAfterSelf DDT', 'T[x]T[z] nodes=2 empty=false attrs=0 xml=<r>xz</r>');
        Observer.Expect('textz ReplaceWith DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz ReplaceWith DEA|code', 'Argument');
        Observer.Expect('textz ReplaceWith DEA', 'T[x2026-03-05]E[d] nodes=2 empty=false attrs=0 xml=<r>x2026-03-05<d /></r>');
        Observer.Expect('textz ReplaceWith EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz ReplaceWith EDA|code', 'Argument');
        Observer.Expect('textz ReplaceWith EDA', 'T[x]E[d] nodes=2 empty=false attrs=0 xml=<r>x<d /></r>');
        Observer.Expect('textz ReplaceWith DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz ReplaceWith DDT|code', 'Argument');
        Observer.Expect('textz ReplaceWith DDT', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('textz ReplaceWith DA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textz ReplaceWith DA|code', 'Argument');
        Observer.Expect('textz ReplaceWith DA', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Verify();
    end;

    [Test]
    procedure SiblingCall_OnlyTextReceiver_WrittenBeforeTheError()
    // CLAIM: what a sibling call on the only text node has written when it raises
    var
        E: XmlElement;
        X: XmlText;
        A: XmlAttribute;
        D: Date;
    begin
        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.AddBeforeSelf(D, XmlElement.Create('d'), A);
        Observer.ObserveError('textx AddBeforeSelf DEA');
        Observer.Observe('textx AddBeforeSelf DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.AddBeforeSelf(XmlElement.Create('d'), D, A);
        Observer.ObserveError('textx AddBeforeSelf EDA');
        Observer.Observe('textx AddBeforeSelf EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.AddBeforeSelf(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('textx AddBeforeSelf DDT');
        Observer.Observe('textx AddBeforeSelf DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.AddAfterSelf(D, XmlElement.Create('d'), A);
        Observer.ObserveError('textx AddAfterSelf DEA');
        Observer.Observe('textx AddAfterSelf DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.AddAfterSelf(XmlElement.Create('d'), D, A);
        Observer.ObserveError('textx AddAfterSelf EDA');
        Observer.Observe('textx AddAfterSelf EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.AddAfterSelf(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('textx AddAfterSelf DDT');
        Observer.Observe('textx AddAfterSelf DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.ReplaceWith(D, XmlElement.Create('d'), A);
        Observer.ObserveError('textx ReplaceWith DEA');
        Observer.Observe('textx ReplaceWith DEA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.ReplaceWith(XmlElement.Create('d'), D, A);
        Observer.ObserveError('textx ReplaceWith EDA');
        Observer.Observe('textx ReplaceWith EDA', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.ReplaceWith(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('textx ReplaceWith DDT');
        Observer.Observe('textx ReplaceWith DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        A := XmlAttribute.Create('n', 'v');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror X.ReplaceWith(D, A);
        Observer.ObserveError('textx ReplaceWith DA');
        Observer.Observe('textx ReplaceWith DA', State(E));

        Observer.Expect('textx AddBeforeSelf DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx AddBeforeSelf DEA|code', 'Argument');
        Observer.Expect('textx AddBeforeSelf DEA', 'T[2026-03-05]E[d]T[x] nodes=3 empty=false attrs=0 xml=<r>2026-03-05<d />x</r>');
        Observer.Expect('textx AddBeforeSelf EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx AddBeforeSelf EDA|code', 'Argument');
        Observer.Expect('textx AddBeforeSelf EDA', 'E[d]T[x] nodes=2 empty=false attrs=0 xml=<r><d />x</r>');
        Observer.Expect('textx AddBeforeSelf DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx AddBeforeSelf DDT|code', 'Argument');
        Observer.Expect('textx AddBeforeSelf DDT', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('textx AddAfterSelf DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx AddAfterSelf DEA|code', 'Argument');
        Observer.Expect('textx AddAfterSelf DEA', 'T[x2026-03-05]E[d] nodes=2 empty=false attrs=0 xml=<r>x2026-03-05<d /></r>');
        Observer.Expect('textx AddAfterSelf EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx AddAfterSelf EDA|code', 'Argument');
        Observer.Expect('textx AddAfterSelf EDA', 'T[x]E[d] nodes=2 empty=false attrs=0 xml=<r>x<d /></r>');
        Observer.Expect('textx AddAfterSelf DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx AddAfterSelf DDT|code', 'Argument');
        Observer.Expect('textx AddAfterSelf DDT', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('textx ReplaceWith DEA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx ReplaceWith DEA|code', 'Argument');
        Observer.Expect('textx ReplaceWith DEA', 'T[2026-03-05]E[d] nodes=2 empty=false attrs=0 xml=<r>2026-03-05<d /></r>');
        Observer.Expect('textx ReplaceWith EDA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx ReplaceWith EDA|code', 'Argument');
        Observer.Expect('textx ReplaceWith EDA', 'E[d] nodes=1 empty=false attrs=0 xml=<r><d /></r>');
        Observer.Expect('textx ReplaceWith DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx ReplaceWith DDT|code', 'Argument');
        Observer.Expect('textx ReplaceWith DDT', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Expect('textx ReplaceWith DA|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('textx ReplaceWith DA|code', 'Argument');
        Observer.Expect('textx ReplaceWith DA', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Verify();
    end;

    [Test]
    procedure ParentCall_ValueThenDocumentType_WrittenBeforeTheError()
    // CLAIM: what Add, AddFirst and ReplaceNodes have written when they raise for a document type behind a value
    var
        E: XmlElement;
        X: XmlText;
        D: Date;
    begin
        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror E.Add(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('parent Add DDT');
        Observer.Observe('parent Add DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror E.AddFirst(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('parent AddFirst DDT');
        Observer.Observe('parent AddFirst DDT', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        asserterror E.ReplaceNodes(D, XmlDocumentType.Create('r'));
        Observer.ObserveError('parent ReplaceNodes DDT');
        Observer.Observe('parent ReplaceNodes DDT', State(E));

        Observer.Expect('parent Add DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('parent Add DDT|code', 'Argument');
        Observer.Expect('parent Add DDT', 'T[x2026-03-05] nodes=1 empty=false attrs=0 xml=<r>x2026-03-05</r>');
        Observer.Expect('parent AddFirst DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('parent AddFirst DDT|code', 'Argument');
        Observer.Expect('parent AddFirst DDT', 'T[x] nodes=1 empty=false attrs=0 xml=<r>x</r>');
        Observer.Expect('parent ReplaceNodes DDT|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('parent ReplaceNodes DDT|code', 'Argument');
        Observer.Expect('parent ReplaceNodes DDT', 'T[2026-03-05] nodes=1 empty=false attrs=0 xml=<r>2026-03-05</r>');
        Observer.Verify();
    end;

    [Test]
    procedure Declaration_NextToValue_OnEmptyElement_OneTextNode()
    // CLAIM: a declaration and a value or text given to an element without content make one text node
    var
        E: XmlElement;
        Decl: XmlDeclaration;
        D: Date;
    begin
        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r', '', Decl, D);
        Observer.Observe('DeclD Create', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.Add(Decl, D);
        Observer.Observe('DeclD Add empty', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.AddFirst(Decl, D);
        Observer.Observe('DeclD AddFirst empty', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.ReplaceNodes(Decl, D);
        Observer.Observe('DeclD ReplaceNodes empty', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r', '', D, Decl);
        Observer.Observe('DDecl Create', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.Add(D, Decl);
        Observer.Observe('DDecl Add empty', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.AddFirst(D, Decl);
        Observer.Observe('DDecl AddFirst empty', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.ReplaceNodes(D, Decl);
        Observer.Observe('DDecl ReplaceNodes empty', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r', '', Decl, 's');
        Observer.Observe('DeclS Create', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.Add(Decl, 's');
        Observer.Observe('DeclS Add empty', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.AddFirst(Decl, 's');
        Observer.Observe('DeclS AddFirst empty', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.ReplaceNodes(Decl, 's');
        Observer.Observe('DeclS ReplaceNodes empty', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r', '', 's', Decl);
        Observer.Observe('SDecl Create', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.Add('s', Decl);
        Observer.Observe('SDecl Add empty', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.AddFirst('s', Decl);
        Observer.Observe('SDecl AddFirst empty', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        E.ReplaceNodes('s', Decl);
        Observer.Observe('SDecl ReplaceNodes empty', State(E));

        Observer.Expect('DeclD Create', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05</r>');
        Observer.Expect('DeclD Add empty', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05</r>');
        Observer.Expect('DeclD AddFirst empty', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05</r>');
        Observer.Expect('DeclD ReplaceNodes empty', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05</r>');
        Observer.Expect('DDecl Create', 'T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('DDecl Add empty', 'T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('DDecl AddFirst empty', 'T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('DDecl ReplaceNodes empty', 'T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('DeclS Create', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s</r>');
        Observer.Expect('DeclS Add empty', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s</r>');
        Observer.Expect('DeclS AddFirst empty', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s</r>');
        Observer.Expect('DeclS ReplaceNodes empty', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s</r>');
        Observer.Expect('SDecl Create', 'T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('SDecl Add empty', 'T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('SDecl AddFirst empty', 'T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('SDecl ReplaceNodes empty', 'T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Verify();
    end;

    [Test]
    procedure Declaration_NextToValue_BesideText()
    // CLAIM: a declaration and a value or text given to an element that holds a text node
    var
        E: XmlElement;
        X: XmlText;
        Decl: XmlDeclaration;
        D: Date;
    begin
        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.Add(Decl, D);
        Observer.Observe('DeclD Add text', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.AddFirst(Decl, D);
        Observer.Observe('DeclD AddFirst text', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.ReplaceNodes(Decl, D);
        Observer.Observe('DeclD ReplaceNodes text', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.Add(D, Decl);
        Observer.Observe('DDecl Add text', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.AddFirst(D, Decl);
        Observer.Observe('DDecl AddFirst text', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.ReplaceNodes(D, Decl);
        Observer.Observe('DDecl ReplaceNodes text', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.Add(Decl, 's');
        Observer.Observe('DeclS Add text', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.AddFirst(Decl, 's');
        Observer.Observe('DeclS AddFirst text', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.ReplaceNodes(Decl, 's');
        Observer.Observe('DeclS ReplaceNodes text', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.Add('s', Decl);
        Observer.Observe('SDecl Add text', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.AddFirst('s', Decl);
        Observer.Observe('SDecl AddFirst text', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        E.ReplaceNodes('s', Decl);
        Observer.Observe('SDecl ReplaceNodes text', State(E));

        Observer.Expect('DeclD Add text', 'T[x<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05] nodes=1 empty=false attrs=0 xml=<r>x&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05</r>');
        Observer.Expect('DeclD AddFirst text', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05]T[x] nodes=2 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05x</r>');
        Observer.Expect('DeclD ReplaceNodes text', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05</r>');
        Observer.Expect('DDecl Add text', 'T[x2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>x2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('DDecl AddFirst text', 'T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>]T[x] nodes=2 empty=false attrs=0 xml=<r>2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;x</r>');
        Observer.Expect('DDecl ReplaceNodes text', 'T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('DeclS Add text', 'T[x<?xml version="1.0" encoding="utf-8" standalone="yes"?>s] nodes=1 empty=false attrs=0 xml=<r>x&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s</r>');
        Observer.Expect('DeclS AddFirst text', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s]T[x] nodes=2 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;sx</r>');
        Observer.Expect('DeclS ReplaceNodes text', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s</r>');
        Observer.Expect('SDecl Add text', 'T[xs<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>xs&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('SDecl AddFirst text', 'T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>]T[x] nodes=2 empty=false attrs=0 xml=<r>s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;x</r>');
        Observer.Expect('SDecl ReplaceNodes text', 'T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Verify();
    end;

    [Test]
    procedure Declaration_NextToValue_AsSibling()
    // CLAIM: a declaration and a value or text given to a sibling method make one text node
    var
        E: XmlElement;
        C: XmlElement;
        Decl: XmlDeclaration;
        D: Date;
    begin
        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(Decl, D);
        Observer.Observe('DeclD AddBeforeSelf', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddAfterSelf(Decl, D);
        Observer.Observe('DeclD AddAfterSelf', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith(Decl, D);
        Observer.Observe('DeclD ReplaceWith', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(D, Decl);
        Observer.Observe('DDecl AddBeforeSelf', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddAfterSelf(D, Decl);
        Observer.Observe('DDecl AddAfterSelf', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith(D, Decl);
        Observer.Observe('DDecl ReplaceWith', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf(Decl, 's');
        Observer.Observe('DeclS AddBeforeSelf', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddAfterSelf(Decl, 's');
        Observer.Observe('DeclS AddAfterSelf', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith(Decl, 's');
        Observer.Observe('DeclS ReplaceWith', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf('s', Decl);
        Observer.Observe('SDecl AddBeforeSelf', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddAfterSelf('s', Decl);
        Observer.Observe('SDecl AddAfterSelf', State(E));

        Clear(E);
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith('s', Decl);
        Observer.Observe('SDecl ReplaceWith', State(E));

        Observer.Expect('DeclD AddBeforeSelf', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05]E[c] nodes=2 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05<c /></r>');
        Observer.Expect('DeclD AddAfterSelf', 'E[c]T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05] nodes=2 empty=false attrs=0 xml=<r><c />&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05</r>');
        Observer.Expect('DeclD ReplaceWith', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>2026-03-05] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;2026-03-05</r>');
        Observer.Expect('DDecl AddBeforeSelf', 'T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>]E[c] nodes=2 empty=false attrs=0 xml=<r>2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;<c /></r>');
        Observer.Expect('DDecl AddAfterSelf', 'E[c]T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=2 empty=false attrs=0 xml=<r><c />2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('DDecl ReplaceWith', 'T[2026-03-05<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>2026-03-05&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('DeclS AddBeforeSelf', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s]E[c] nodes=2 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s<c /></r>');
        Observer.Expect('DeclS AddAfterSelf', 'E[c]T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s] nodes=2 empty=false attrs=0 xml=<r><c />&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s</r>');
        Observer.Expect('DeclS ReplaceWith', 'T[<?xml version="1.0" encoding="utf-8" standalone="yes"?>s] nodes=1 empty=false attrs=0 xml=<r>&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;s</r>');
        Observer.Expect('SDecl AddBeforeSelf', 'T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>]E[c] nodes=2 empty=false attrs=0 xml=<r>s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;<c /></r>');
        Observer.Expect('SDecl AddAfterSelf', 'E[c]T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=2 empty=false attrs=0 xml=<r><c />s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Expect('SDecl ReplaceWith', 'T[s<?xml version="1.0" encoding="utf-8" standalone="yes"?>] nodes=1 empty=false attrs=0 xml=<r>s&lt;?xml version="1.0" encoding="utf-8" standalone="yes"?&gt;</r>');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ClosingDateTimeDurationDecimalOption()
    // CLAIM: a closing date is written as its date; Time with milliseconds, negative, long and zero Duration, a zero Decimal written as -0.00 and an Option field
    var
        E: XmlElement;
        DV: Date;
        TV: Time;
        Dur: Duration;
        Dec: Decimal;
        R: Record "ALT Universal" temporary;
    begin
        Clear(E);
        DV := ClosingDate(DMY2Date(31, 12, 2025));
        E := XmlElement.Create('r', '', DV);
        Observer.Observe('Closing Create', State(E));

        Clear(E);
        DV := ClosingDate(DMY2Date(31, 12, 2025));
        E := XmlElement.Create('r');
        E.Add(DV);
        Observer.Observe('Closing Add', State(E));

        Clear(E);
        DV := ClosingDate(DMY2Date(29, 2, 2024));
        E := XmlElement.Create('r', '', DV);
        Observer.Observe('ClosingLeap Create', State(E));

        Clear(E);
        DV := ClosingDate(DMY2Date(29, 2, 2024));
        E := XmlElement.Create('r');
        E.Add(DV);
        Observer.Observe('ClosingLeap Add', State(E));

        Clear(E);
        TV := 235959.123T;
        E := XmlElement.Create('r', '', TV);
        Observer.Observe('TimeMs Create', State(E));

        Clear(E);
        TV := 235959.123T;
        E := XmlElement.Create('r');
        E.Add(TV);
        Observer.Observe('TimeMs Add', State(E));

        Clear(E);
        Dur := -90000;
        E := XmlElement.Create('r', '', Dur);
        Observer.Observe('DurNeg Create', State(E));

        Clear(E);
        Dur := -90000;
        E := XmlElement.Create('r');
        E.Add(Dur);
        Observer.Observe('DurNeg Add', State(E));

        Clear(E);
        Dur := 183845123;
        E := XmlElement.Create('r', '', Dur);
        Observer.Observe('DurDays Create', State(E));

        Clear(E);
        Dur := 183845123;
        E := XmlElement.Create('r');
        E.Add(Dur);
        Observer.Observe('DurDays Add', State(E));

        Clear(E);
        Dur := 0;
        E := XmlElement.Create('r', '', Dur);
        Observer.Observe('DurZero Create', State(E));

        Clear(E);
        Dur := 0;
        E := XmlElement.Create('r');
        E.Add(Dur);
        Observer.Observe('DurZero Add', State(E));

        Clear(E);
        Dec := -0.00;
        E := XmlElement.Create('r', '', Dec);
        Observer.Observe('DecNegZero Create', State(E));

        Clear(E);
        Dec := -0.00;
        E := XmlElement.Create('r');
        E.Add(Dec);
        Observer.Observe('DecNegZero Add', State(E));

        Clear(E);
        Clear(R);
        R."Option Field" := R."Option Field"::Active;
        E := XmlElement.Create('r', '', R."Option Field");
        Observer.Observe('RecOption Create', State(E));

        Clear(E);
        Clear(R);
        R."Option Field" := R."Option Field"::Active;
        E := XmlElement.Create('r');
        E.Add(R."Option Field");
        Observer.Observe('RecOption Add', State(E));

        Observer.Expect('Closing Create', 'T[2025-12-31] nodes=1 empty=false attrs=0 xml=<r>2025-12-31</r>');
        Observer.Expect('Closing Add', 'T[2025-12-31] nodes=1 empty=false attrs=0 xml=<r>2025-12-31</r>');
        Observer.Expect('ClosingLeap Create', 'T[2024-02-29] nodes=1 empty=false attrs=0 xml=<r>2024-02-29</r>');
        Observer.Expect('ClosingLeap Add', 'T[2024-02-29] nodes=1 empty=false attrs=0 xml=<r>2024-02-29</r>');
        Observer.Expect('TimeMs Create', 'T[23:59:59.123] nodes=1 empty=false attrs=0 xml=<r>23:59:59.123</r>');
        Observer.Expect('TimeMs Add', 'T[23:59:59.123] nodes=1 empty=false attrs=0 xml=<r>23:59:59.123</r>');
        Observer.Expect('DurNeg Create', 'T[-P0DT0H1M30.0S] nodes=1 empty=false attrs=0 xml=<r>-P0DT0H1M30.0S</r>');
        Observer.Expect('DurNeg Add', 'T[-P0DT0H1M30.0S] nodes=1 empty=false attrs=0 xml=<r>-P0DT0H1M30.0S</r>');
        Observer.Expect('DurDays Create', 'T[P2DT3H4M5.123S] nodes=1 empty=false attrs=0 xml=<r>P2DT3H4M5.123S</r>');
        Observer.Expect('DurDays Add', 'T[P2DT3H4M5.123S] nodes=1 empty=false attrs=0 xml=<r>P2DT3H4M5.123S</r>');
        Observer.Expect('DurZero Create', 'T[P0DT0H0M0.0S] nodes=1 empty=false attrs=0 xml=<r>P0DT0H0M0.0S</r>');
        Observer.Expect('DurZero Add', 'T[P0DT0H0M0.0S] nodes=1 empty=false attrs=0 xml=<r>P0DT0H0M0.0S</r>');
        Observer.Expect('DecNegZero Create', 'T[0] nodes=1 empty=false attrs=0 xml=<r>0</r>');
        Observer.Expect('DecNegZero Add', 'T[0] nodes=1 empty=false attrs=0 xml=<r>0</r>');
        Observer.Expect('RecOption Create', 'T[2] nodes=1 empty=false attrs=0 xml=<r>2</r>');
        Observer.Expect('RecOption Add', 'T[2] nodes=1 empty=false attrs=0 xml=<r>2</r>');
        Observer.Verify();
    end;

    [Test]
    procedure Content_ValuesUnderGerman_WrittenTheSame()
    // CLAIM: values are written the same when the session language is German
    var
        E: XmlElement;
        OldLanguage: Integer;
    begin
        OldLanguage := GlobalLanguage();

        Clear(E);
        GlobalLanguage(1031);
        E := XmlElement.Create('r', '', 1234.5, ' ', DMY2Date(5, 3, 2026), ' ', true, ' ', 143015T);
        GlobalLanguage(OldLanguage);
        Observer.Observe('German Create', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        GlobalLanguage(1031);
        E.Add(1234.5, ' ', DMY2Date(5, 3, 2026), ' ', true, ' ', 143015T);
        GlobalLanguage(OldLanguage);
        Observer.Observe('German Add', State(E));

        GlobalLanguage(1031);
        Observer.Observe('language is German', Format(true));
        GlobalLanguage(OldLanguage);

        Observer.Expect('German Create', 'T[1234.5 2026-03-05 true 14:30:15] nodes=1 empty=false attrs=0 xml=<r>1234.5 2026-03-05 true 14:30:15</r>');
        Observer.Expect('German Add', 'T[1234.5 2026-03-05 true 14:30:15] nodes=1 empty=false attrs=0 xml=<r>1234.5 2026-03-05 true 14:30:15</r>');
        Observer.Expect('language is German', 'Ja');
        Observer.Verify();
    end;

    [Test]
    procedure TextReceiver_IntegerAndTextSiblings_NodeCount()
    // CLAIM: an Integer or a value added next to a text node joins the text before it; several texts make one node
    var
        E: XmlElement;
        C: XmlElement;
        X: XmlText;
        Z: XmlText;
        D: Date;
    begin
        Clear(E);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        X.AddAfterSelf(5);
        Observer.Observe('X AddAfterSelf 5', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        X.AddAfterSelf(1000);
        Observer.Observe('X AddAfterSelf 1000', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        X.AddAfterSelf(-5);
        Observer.Observe('X AddAfterSelf neg', State(E));

        Clear(E);
        D := DMY2Date(5, 3, 2026);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        X.AddAfterSelf(D);
        Observer.Observe('X AddAfterSelf D', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        X.AddAfterSelf('s');
        Observer.Observe('X AddAfterSelf s', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        X.AddBeforeSelf(5);
        Observer.Observe('X AddBeforeSelf 5', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        Z.AddBeforeSelf(5);
        Observer.Observe('textz AddBeforeSelf 5', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        X.AddBeforeSelf(1000);
        Observer.Observe('X AddBeforeSelf 1000', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        X := XmlText.Create('x');
        E.Add(X);
        Z := XmlText.Create('z');
        E.Add(Z);
        Z.AddBeforeSelf(1000);
        Observer.Observe('textz AddBeforeSelf 1000', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddAfterSelf('s', 't');
        Observer.Observe('C AddAfterSelf st', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.ReplaceWith('s', 't');
        Observer.Observe('C ReplaceWith st', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
        C.AddBeforeSelf('s', 't');
        Observer.Observe('C AddBeforeSelf st', State(E));

        Observer.Expect('X AddAfterSelf 5', 'T[x5] nodes=1 empty=false attrs=0 xml=<r>x5</r>');
        Observer.Expect('X AddAfterSelf 1000', 'T[x1000] nodes=1 empty=false attrs=0 xml=<r>x1000</r>');
        Observer.Expect('X AddAfterSelf neg', 'T[x-5] nodes=1 empty=false attrs=0 xml=<r>x-5</r>');
        Observer.Expect('X AddAfterSelf D', 'T[x2026-03-05] nodes=1 empty=false attrs=0 xml=<r>x2026-03-05</r>');
        Observer.Expect('X AddAfterSelf s', 'T[xs] nodes=1 empty=false attrs=0 xml=<r>xs</r>');
        Observer.Expect('X AddBeforeSelf 5', 'T[5]T[x] nodes=2 empty=false attrs=0 xml=<r>5x</r>');
        Observer.Expect('textz AddBeforeSelf 5', 'T[x5]T[z] nodes=2 empty=false attrs=0 xml=<r>x5z</r>');
        Observer.Expect('X AddBeforeSelf 1000', 'T[1000]T[x] nodes=2 empty=false attrs=0 xml=<r>1000x</r>');
        Observer.Expect('textz AddBeforeSelf 1000', 'T[x1000]T[z] nodes=2 empty=false attrs=0 xml=<r>x1000z</r>');
        Observer.Expect('C AddAfterSelf st', 'E[c]T[st] nodes=2 empty=false attrs=0 xml=<r><c />st</r>');
        Observer.Expect('C ReplaceWith st', 'T[st] nodes=1 empty=false attrs=0 xml=<r>st</r>');
        Observer.Expect('C AddBeforeSelf st', 'T[st]E[c] nodes=2 empty=false attrs=0 xml=<r>st<c /></r>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_Add_ValueStatementRaises()
    // CLAIM: XmlDocument.Add of a value that is not a node raises as a statement; 0D does not
    var
        Doc: XmlDocument;
        D: Date;
    begin
        Clear(Doc);
        D := DMY2Date(5, 3, 2026);
        Doc := XmlDocument.Create();
        asserterror Doc.Add(D);
        Observer.ObserveError('Doc Add date');
        Observer.Observe('Doc Add date', DocState(Doc));

        Clear(Doc);
        Doc := XmlDocument.Create();
        Doc.Add(0D);
        Observer.Observe('Doc Add zero', DocState(Doc));

        Clear(Doc);
        Doc := XmlDocument.Create();
        asserterror Doc.Add(5);
        Observer.ObserveError('Doc Add int');
        Observer.Observe('Doc Add int', DocState(Doc));

        Clear(Doc);
        Doc := XmlDocument.Create();
        asserterror Doc.Add('s');
        Observer.ObserveError('Doc Add text');
        Observer.Observe('Doc Add text', DocState(Doc));

        Clear(Doc);
        Doc := XmlDocument.Create();
        asserterror Doc.Add(1.5);
        Observer.ObserveError('Doc Add dec');
        Observer.Observe('Doc Add dec', DocState(Doc));

        Clear(Doc);
        Doc := XmlDocument.Create();
        asserterror Doc.Add(true);
        Observer.ObserveError('Doc Add bool');
        Observer.Observe('Doc Add bool', DocState(Doc));

        Observer.Expect('Doc Add date|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('Doc Add date|code', 'Argument');
        Observer.Expect('Doc Add date', 'docnodes=0');
        Observer.Expect('Doc Add zero', 'docnodes=0');
        Observer.Expect('Doc Add int|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('Doc Add int|code', 'Argument');
        Observer.Expect('Doc Add int', 'docnodes=0');
        Observer.Expect('Doc Add text|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('Doc Add text|code', 'Argument');
        Observer.Expect('Doc Add text', 'docnodes=0');
        Observer.Expect('Doc Add dec|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('Doc Add dec|code', 'Argument');
        Observer.Expect('Doc Add dec', 'docnodes=0');
        Observer.Expect('Doc Add bool|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('Doc Add bool|code', 'Argument');
        Observer.Expect('Doc Add bool', 'docnodes=0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_Add_ValueResultUsed()
    // CLAIM: XmlDocument.Add of a value returns false when the result is used; 0D returns true
    var
        Doc: XmlDocument;
        D: Date;
        Ok: Boolean;
    begin
        Clear(Doc);
        Ok := false;
        D := DMY2Date(5, 3, 2026);
        Doc := XmlDocument.Create();
        Ok := Doc.Add(D);
        Observer.Observe('Doc AddUsed date result', Format(Ok, 0, 9));
        Observer.Observe('Doc AddUsed date', DocState(Doc));

        Clear(Doc);
        Ok := false;
        Doc := XmlDocument.Create();
        Ok := Doc.Add(0D);
        Observer.Observe('Doc AddUsed zero result', Format(Ok, 0, 9));
        Observer.Observe('Doc AddUsed zero', DocState(Doc));

        Clear(Doc);
        Ok := false;
        Doc := XmlDocument.Create();
        Ok := Doc.Add(5);
        Observer.Observe('Doc AddUsed int result', Format(Ok, 0, 9));
        Observer.Observe('Doc AddUsed int', DocState(Doc));

        Clear(Doc);
        Ok := false;
        Doc := XmlDocument.Create();
        Ok := Doc.Add('s');
        Observer.Observe('Doc AddUsed text result', Format(Ok, 0, 9));
        Observer.Observe('Doc AddUsed text', DocState(Doc));

        Clear(Doc);
        Ok := false;
        Doc := XmlDocument.Create();
        Ok := Doc.Add(1.5);
        Observer.Observe('Doc AddUsed dec result', Format(Ok, 0, 9));
        Observer.Observe('Doc AddUsed dec', DocState(Doc));

        Clear(Doc);
        Ok := false;
        Doc := XmlDocument.Create();
        Ok := Doc.Add(true);
        Observer.Observe('Doc AddUsed bool result', Format(Ok, 0, 9));
        Observer.Observe('Doc AddUsed bool', DocState(Doc));

        Observer.Expect('Doc AddUsed date result', 'false');
        Observer.Expect('Doc AddUsed date', 'docnodes=0');
        Observer.Expect('Doc AddUsed zero result', 'true');
        Observer.Expect('Doc AddUsed zero', 'docnodes=0');
        Observer.Expect('Doc AddUsed int result', 'false');
        Observer.Expect('Doc AddUsed int', 'docnodes=0');
        Observer.Expect('Doc AddUsed text result', 'false');
        Observer.Expect('Doc AddUsed text', 'docnodes=0');
        Observer.Expect('Doc AddUsed dec result', 'false');
        Observer.Expect('Doc AddUsed dec', 'docnodes=0');
        Observer.Expect('Doc AddUsed bool result', 'false');
        Observer.Expect('Doc AddUsed bool', 'docnodes=0');
        Observer.Verify();
    end;

    [Test]
    procedure Content_EmptyValueWithAttributeAndDocumentTypeCalls()
    // CLAIM: an empty value next to an attribute writes the attribute, adds no child node and leaves the element not empty; a document type raises an Argument error in Create, and in ReplaceNodes behind a string after that string is written
    var
        E: XmlElement;
    begin
        Clear(E);
        asserterror E := XmlElement.Create('r', '', 0D, XmlDocumentType.Create('r'));
        Observer.ObserveError('Create 0D DocType');

        Clear(E);
        asserterror E := XmlElement.Create('r', '', DMY2Date(5, 3, 2026), XmlDocumentType.Create('r'));
        Observer.ObserveError('Create D DocType');

        Clear(E);
        E := XmlElement.Create('r', '', 0D, XmlAttribute.Create('n', 'v'));
        Observer.Observe('Create 0D attribute', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        E.Add(0D, XmlAttribute.Create('n', 'v'));
        Observer.Observe('Add 0D attribute', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        E.Add('old');
        E.ReplaceNodes(0D, XmlAttribute.Create('n', 'v'));
        Observer.Observe('ReplaceNodes 0D attribute', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        E.Add('old');
        asserterror E.ReplaceNodes('s', XmlDocumentType.Create('r'), DMY2Date(5, 3, 2026));
        Observer.ObserveError('ReplaceNodes s DocType D');
        Observer.Observe('ReplaceNodes s DocType D', State(E));

        Clear(E);
        E := XmlElement.Create('r');
        asserterror E.Add(XmlDocumentType.Create('r'), '', DMY2Date(5, 3, 2026));
        Observer.ObserveError('Add DocType empty D');
        Observer.Observe('Add DocType empty D', State(E));

        Observer.Expect('Create 0D DocType|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('Create 0D DocType|code', 'Argument');
        Observer.Expect('Create D DocType|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('Create D DocType|code', 'Argument');
        Observer.Expect('ReplaceNodes s DocType D|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('ReplaceNodes s DocType D|code', 'Argument');
        Observer.Expect('Add DocType empty D|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('Add DocType empty D|code', 'Argument');
        Observer.Expect('Create 0D attribute', ' nodes=0 empty=false attrs=1 xml=<r n="v"></r>');
        Observer.Expect('Add 0D attribute', ' nodes=0 empty=false attrs=1 xml=<r n="v"></r>');
        Observer.Expect('ReplaceNodes 0D attribute', ' nodes=0 empty=false attrs=1 xml=<r n="v"></r>');
        Observer.Expect('ReplaceNodes s DocType D', 'T[s] nodes=1 empty=false attrs=0 xml=<r>s</r>');
        Observer.Expect('Add DocType empty D', ' nodes=0 empty=true attrs=0 xml=<r />');
        Observer.Verify();
    end;

    local procedure State(E: XmlElement): Text
    var
        L: XmlNodeList;
        N: XmlNode;
        Nodes: Text;
        Txt: Text;
        LineFeed: Char;
        CarriageReturn: Char;
    begin
        LineFeed := 10;
        CarriageReturn := 13;
        E.WriteTo(Txt);
        Txt := Txt.Replace(Format(CarriageReturn), '').Replace(Format(LineFeed), '').Replace('  <', '<');
        L := E.GetChildNodes();
        foreach N in L do
            if N.IsXmlText() then
                Nodes += 'T[' + N.AsXmlText().Value() + ']'
            else
                Nodes += 'E[' + N.AsXmlElement().Name() + ']';
        exit(StrSubstNo('%1 nodes=%2 empty=%3 attrs=%4 xml=%5', Nodes, L.Count(), Format(E.IsEmpty(), 0, 9), E.Attributes().Count(), Txt));
    end;

    local procedure DocState(Doc: XmlDocument): Text
    var
        L: XmlNodeList;
    begin
        L := Doc.GetChildNodes();
        exit(StrSubstNo('docnodes=%1', L.Count()));
    end;
}
