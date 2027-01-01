// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnode/xmlnode-selectnodes-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 28.5 service tier (al-runner issue 10153); every literal asserted below is what that tier produced. The corpus CI matrix checks it on all three majors.
// Facts: SelectNodes and SelectSingleNode with an attribute as the context node answer the same for every state of the
// namespace manager (initialized with no binding, a binding declared in an inner scope, a base binding with an inner scope
// left open, with and without a second binding in it, a removed binding), for a relative, a parent, an absolute and an invalid
// path: false with the result used, the output and the last error as they were, and NotSupportedOperation as a statement.
// The same holds for an attribute with no prefix, a namespace declaration, a prefixed and an xml: attribute, on an element of
// a document, on an element of no document and detached. An element as the context node does read the manager state.
// BC versions: 27, 28, 29

codeunit 74196 "LT Xml Attr XPath Managers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Doc: XmlDocument;

    // Kind: 1 xmlns:n, 3 x, 4 n:q, 5 xml:space. Place: 0 on an element of a document, 1 on an element of no document, 2 detached.
    local procedure Attr(Kind: Integer; Place: Integer; var A: XmlAttribute)
    var
        Root: XmlElement;
        E: XmlElement;
        New: XmlAttribute;
    begin
        if Place = 0 then begin
            XmlDocument.ReadFrom('<r xmlns:n="urn:n" p="1" x="2" n:q="3" xml:space="preserve"><c k="a"/><n:c/></r>', Doc);
            Doc.GetRoot(Root);
            Root.Attributes().Get(Kind, A);
            exit;
        end;
        case Kind of
            1:
                New := XmlAttribute.CreateNamespaceDeclaration('n', 'urn:n');
            3:
                New := XmlAttribute.Create('x', '2');
            4:
                New := XmlAttribute.Create('q', 'urn:n', '3');
            5:
                New := XmlAttribute.Create('space', 'http://www.w3.org/XML/1998/namespace', 'preserve');
        end;
        if Place = 2 then begin
            A := New;
            exit;
        end;
        E := XmlElement.Create('r');
        E.Add(XmlElement.Create('c'));
        E.Add(New);
        E.Attributes().Get(1, A);
    end;

    // St 1 = initialized, no binding; 2 = binding declared in an inner scope; 3 = base binding and an empty inner scope;
    // 4 = base binding and another in an inner scope; 5 = base binding removed. 0 = no manager argument.
    local procedure Setup(St: Integer; var M: XmlNamespaceManager)
    begin
        case St of
            1:
                begin
                    M.PushScope();
                    M.PopScope();
                end;
            2:
                begin
                    M.PushScope();
                    M.AddNamespace('m', 'urn:n');
                end;
            3:
                begin
                    M.AddNamespace('m', 'urn:n');
                    M.PushScope();
                end;
            4:
                begin
                    M.AddNamespace('m', 'urn:n');
                    M.PushScope();
                    M.AddNamespace('k', 'urn:k');
                end;
            5:
                begin
                    M.AddNamespace('m', 'urn:n');
                    M.RemoveNamespace('m', 'urn:n');
                end;
        end;
    end;

    // Recv: 0 XmlNode holding the attribute, 1 XmlAttribute. Meth: 0 SelectNodes, 1 SelectSingleNode.
    local procedure Invoke(Recv: Integer; Meth: Integer; St: Integer; Used: Boolean; P: Text; var A: XmlAttribute; var N: XmlNode; var M: XmlNamespaceManager; var L: XmlNodeList; var F: XmlNode): Boolean
    var
        Ok: Boolean;
    begin
        if Used then begin
            if Recv = 0 then begin
                if Meth = 0 then begin
                    if St = 0 then Ok := N.SelectNodes(P, L) else Ok := N.SelectNodes(P, M, L);
                end else
                    if St = 0 then Ok := N.SelectSingleNode(P, F) else Ok := N.SelectSingleNode(P, M, F);
            end else begin
                if Meth = 0 then begin
                    if St = 0 then Ok := A.SelectNodes(P, L) else Ok := A.SelectNodes(P, M, L);
                end else
                    if St = 0 then Ok := A.SelectSingleNode(P, F) else Ok := A.SelectSingleNode(P, M, F);
            end;
            exit(Ok);
        end;
        if Recv = 0 then begin
            if Meth = 0 then begin
                if St = 0 then N.SelectNodes(P, L) else N.SelectNodes(P, M, L);
            end else
                if St = 0 then N.SelectSingleNode(P, F) else N.SelectSingleNode(P, M, F);
        end else begin
            if Meth = 0 then begin
                if St = 0 then A.SelectNodes(P, L) else A.SelectNodes(P, M, L);
            end else
                if St = 0 then A.SelectSingleNode(P, F) else A.SelectSingleNode(P, M, F);
        end;
    end;

    // The answer of one cell with the state of its output and of the last error.
    local procedure Cell(Kind: Integer; Place: Integer; Recv: Integer; Meth: Integer; St: Integer; Used: Boolean; P: Text): Text
    var
        A: XmlAttribute;
        N: XmlNode;
        M: XmlNamespaceManager;
        L: XmlNodeList;
        F: XmlNode;
        P2: XmlElement;
        R: Text;
    begin
        Attr(Kind, Place, A);
        N := A.AsXmlNode();
        Setup(St, M);
        asserterror Error('prior');
        if Used then
            R := Format(Invoke(Recv, Meth, St, true, P, A, N, M, L, F)) + ' ' + GetLastErrorText()
        else begin
            asserterror begin
                Invoke(Recv, Meth, St, false, P, A, N, M, L, F);
                Error('returned');
            end;
            R := GetLastErrorText() + '|' + GetLastErrorCode();
        end;
        if Meth = 0 then
            exit(R + ' count ' + Format(L.Count()));
        // The output node is still never assigned: a member of it raises.
        asserterror if F.GetParent(P2) then;
        exit(R + ' node ' + GetLastErrorCode());
    end;

    local procedure Add(var Seen: Text; R: Text)
    begin
        if StrPos(Seen, '[' + R + ']') = 0 then
            Seen += '[' + R + ']';
    end;

    local procedure ManagerStates(Meth: Integer; Used: Boolean): Text
    var
        St: Integer;
        Recv: Integer;
        I: Integer;
        Paths: array[4] of Text;
        Seen: Text;
    begin
        Paths[1] := '../m:c';
        Paths[2] := '..';
        Paths[3] := '/r';
        Paths[4] := '[[';
        for St := 1 to 5 do
            for Recv := 0 to 1 do
                for I := 1 to 4 do
                    Add(Seen, Cell(3, 0, Recv, Meth, St, Used, Paths[I]));
        exit(Seen);
    end;

    local procedure KindsAndPlaces(Meth: Integer; Used: Boolean): Text
    var
        Kind: Integer;
        Place: Integer;
        Recv: Integer;
        Seen: Text;
    begin
        for Kind := 1 to 5 do
            if Kind <> 2 then
                for Place := 0 to 2 do
                    for Recv := 0 to 1 do
                        Add(Seen, Cell(Kind, Place, Recv, Meth, 0, Used, '..'));
        exit(Seen);
    end;

    [Test]
    procedure Manager_States()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('nodes_used', ManagerStates(0, true));
        Observer.Observe('single_used', ManagerStates(1, true));
        Observer.Observe('nodes_statement', ManagerStates(0, false));
        Observer.Observe('single_statement', ManagerStates(1, false));
        Observer.Expect('nodes_used', '[No prior count 0]');
        Observer.Expect('single_used', '[No prior node NotInitialized]');
        Observer.Expect('nodes_statement', '[The requested operation is not supported.|NotSupportedOperation count 0]');
        Observer.Expect('single_statement', '[The requested operation is not supported.|NotSupportedOperation node NotInitialized]');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Kinds_And_Places()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('nodes_used', KindsAndPlaces(0, true));
        Observer.Observe('single_used', KindsAndPlaces(1, true));
        Observer.Observe('nodes_statement', KindsAndPlaces(0, false));
        Observer.Observe('single_statement', KindsAndPlaces(1, false));
        Observer.Expect('nodes_used', '[No prior count 0]');
        Observer.Expect('single_used', '[No prior node NotInitialized]');
        Observer.Expect('nodes_statement', '[The requested operation is not supported.|NotSupportedOperation count 0]');
        Observer.Expect('single_statement', '[The requested operation is not supported.|NotSupportedOperation node NotInitialized]');
        Observer.Verify();
    end;

    // What an element answers for a prefixed path with a manager of state St, a fresh variable per call.
    local procedure ElementAnswer(St: Integer): Text
    var
        A: XmlAttribute;
        Root: XmlElement;
        M: XmlNamespaceManager;
        L: XmlNodeList;
    begin
        Attr(3, 0, A);
        Doc.GetRoot(Root);
        Setup(St, M);
        exit('[' + Format(Root.SelectNodes('m:c', M, L)) + ']');
    end;

    [Test]
    procedure Element_Reads_The_Manager_State()
    var
        Observer: Codeunit "Probe Observer";
        St: Integer;
        R: Text;
    begin
        for St := 1 to 5 do
            R += ElementAnswer(St);
        Observer.Observe('element', R);
        Observer.Expect('element', '[No][Yes][Yes][Yes][No]');
        Observer.Verify();
    end;
}
