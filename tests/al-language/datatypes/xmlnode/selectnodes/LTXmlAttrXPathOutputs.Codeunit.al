// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnode/xmlnode-selectnodes-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10153); every literal asserted below is what those tiers produced. The corpus CI matrix checks it again.
// Facts: SelectNodes and SelectSingleNode with an attribute as the context node leave their output as it was: an output list
// that holds nodes keeps them, an output node variable that holds a node keeps it, a never-assigned one stays never assigned
// (result used and statement form, with and without a namespace manager, XmlNode and XmlAttribute receivers). More XPath axes
// and functions from an XmlNode that holds an attribute answer false the same way. An XmlAttribute that is cleared, or was left
// empty by an XmlAttributeCollection.Get that found nothing, raises NotInitialized naming XmlNode like a never-assigned one,
// in the result-used and the statement form, for SelectNodes and SelectSingleNode.
// Also: the axes namespace::, ancestor-or-self::, following::, preceding::, the functions name(), local-name(), position(), last(), not(), a literal and a variable reference answer the same from an XmlNode and an XmlAttribute, both methods, with no, a never-assigned and a bound namespace manager; Clear of an empty XmlAttribute (never assigned or after a miss) raises like the uninitialised one; a list a query left empty, a cleared list, a not-found node and a cleared node stay as they were.
// BC versions: 27, 28, 29

codeunit 74028 "LT Xml Attr XPath Outputs"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Doc: XmlDocument;

    local procedure Load()
    begin
        XmlDocument.ReadFrom('<r xmlns:n="urn:n" p="1" x="2" n:q="3"><c k="a"/><c k="b"><d/></c><x/></r>', Doc);
    end;

    local procedure NodeX(var N: XmlNode)
    begin
        Load();
        Doc.SelectSingleNode('/r/@x', N);
    end;

    local procedure AttrX(var A: XmlAttribute)
    var
        Root: XmlElement;
    begin
        Load();
        Doc.GetRoot(Root);
        Root.Attributes().Get('x', A);
    end;

    local procedure ErrorOf(): Text
    begin
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure List_Holding_Nodes_Kept()
    var
        Observer: Codeunit "Probe Observer";
        N: XmlNode;
        A: XmlAttribute;
        L: XmlNodeList;
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('m', 'urn:n');
        NodeX(N);
        Doc.SelectNodes('//c', L);
        Observer.Observe('node_used', Format(N.SelectNodes('..', L)) + ':' + Format(L.Count()));
        Doc.SelectNodes('//c', L);
        Observer.Observe('node_manager', Format(N.SelectNodes('..', Mgr, L)) + ':' + Format(L.Count()));
        AttrX(A);
        Doc.SelectNodes('//c', L);
        Observer.Observe('attr_used', Format(A.SelectNodes('..', L)) + ':' + Format(L.Count()));
        Doc.SelectNodes('//c', L);
        Observer.Observe('attr_manager', Format(A.SelectNodes('..', Mgr, L)) + ':' + Format(L.Count()));
        Doc.SelectNodes('//c', L);
        asserterror A.SelectNodes('..', L);
        Observer.Observe('attr_statement', ErrorOf() + '|' + Format(L.Count()));
        Doc.SelectNodes('//c', L);
        asserterror N.SelectNodes('..', Mgr, L);
        Observer.Observe('node_statement_manager', ErrorOf() + '|' + Format(L.Count()));
        Observer.Expect('node_used', 'No:2');
        Observer.Expect('node_manager', 'No:2');
        Observer.Expect('attr_used', 'No:2');
        Observer.Expect('attr_manager', 'No:2');
        Observer.Expect('attr_statement', 'The requested operation is not supported.|NotSupportedOperation|2');
        Observer.Expect('node_statement_manager', 'The requested operation is not supported.|NotSupportedOperation|2');
        Observer.Verify();
    end;

    [Test]
    procedure Single_Output_Kept()
    var
        Observer: Codeunit "Probe Observer";
        N: XmlNode;
        A: XmlAttribute;
        F: XmlNode;
        G: XmlNode;
        P: XmlElement;
        Mgr: XmlNamespaceManager;
        Ok: Boolean;
    begin
        Mgr.AddNamespace('m', 'urn:n');
        NodeX(N);
        Doc.SelectSingleNode('//c', F);
        Observer.Observe('node_used', Format(N.SelectSingleNode('..', F)) + ':' + F.AsXmlElement().Name());
        AttrX(A);
        Doc.SelectSingleNode('//c', F);
        Observer.Observe('attr_used', Format(A.SelectSingleNode('..', F)) + ':' + F.AsXmlElement().Name());
        Doc.SelectSingleNode('//c', F);
        Observer.Observe('attr_manager', Format(A.SelectSingleNode('..', Mgr, F)) + ':' + F.AsXmlElement().Name());
        Doc.SelectSingleNode('//c', F);
        Observer.Observe('node_manager', Format(N.SelectSingleNode('..', Mgr, F)) + ':' + F.AsXmlElement().Name());
        Doc.SelectSingleNode('//c', F);
        asserterror A.SelectSingleNode('..', F);
        Observer.Observe('attr_statement', ErrorOf() + '|' + F.AsXmlElement().Name());
        Ok := N.SelectSingleNode('..', G);
        Observer.Observe('never_assigned', Format(Ok) + ':' + Format(G.IsXmlText()) + ':' + Format(G.IsXmlDocument()));
        asserterror Ok := G.GetParent(P);
        Observer.Observe('never_assigned_parent', ErrorOf());
        Observer.Expect('node_used', 'No:c');
        Observer.Expect('attr_used', 'No:c');
        Observer.Expect('attr_manager', 'No:c');
        Observer.Expect('node_manager', 'No:c');
        Observer.Expect('attr_statement', 'The requested operation is not supported.|NotSupportedOperation|c');
        Observer.Expect('never_assigned', 'No:No:No');
        Observer.Expect('never_assigned_parent', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Node_OtherAxesAndFunctions()
    var
        Observer: Codeunit "Probe Observer";
        N: XmlNode;
        L: XmlNodeList;
        F: XmlNode;
        P: Text;
        Paths: List of [Text];
        Nodes: Text;
        Single: Text;
    begin
        Paths.Add('child::*');
        Paths.Add('descendant::*');
        Paths.Add('following-sibling::*');
        Paths.Add('attribute::*');
        Paths.Add('@*');
        Paths.Add('text()');
        Paths.Add('../c[@k=''b'']');
        Paths.Add('../c | ../x');
        Paths.Add('count(../c)');
        Paths.Add('string(.)');
        foreach P in Paths do begin
            NodeX(N);
            Nodes += Format(N.SelectNodes(P, L)) + ':' + Format(L.Count()) + ';';
            NodeX(N);
            Single += Format(N.SelectSingleNode(P, F)) + ';';
        end;
        Observer.Observe('nodes', Nodes);
        Observer.Observe('single', Single);
        Observer.Expect('nodes', 'No:0;No:0;No:0;No:0;No:0;No:0;No:0;No:0;No:0;No:0;');
        Observer.Expect('single', 'No;No;No;No;No;No;No;No;No;No;');
        Observer.Verify();
    end;

    [Test]
    procedure Unassigned_Attribute_States()
    var
        Observer: Codeunit "Probe Observer";
        A: XmlAttribute;
        B: XmlAttribute;
        Root: XmlElement;
        L: XmlNodeList;
        F: XmlNode;
        Ok: Boolean;
    begin
        AttrX(A);
        Clear(A);
        asserterror Ok := A.SelectNodes('.', L);
        Observer.Observe('cleared_nodes', ErrorOf());
        asserterror Ok := A.SelectSingleNode('.', F);
        Observer.Observe('cleared_single', ErrorOf());
        Doc.GetRoot(Root);
        Ok := Root.Attributes().Get('nope', B);
        asserterror Ok := B.SelectNodes('.', L);
        Observer.Observe('missed_get_nodes', Format(Ok) + ':' + ErrorOf());
        asserterror Ok := B.SelectSingleNode('.', F);
        Observer.Observe('missed_get_single', ErrorOf());
        Clear(B);
        asserterror B.SelectNodes('..', L);
        Observer.Observe('statement_nodes', ErrorOf());
        asserterror B.SelectSingleNode('..', F);
        Observer.Observe('statement_single', ErrorOf());
        Observer.Expect('cleared_nodes', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('cleared_single', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('missed_get_nodes', 'No:Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('missed_get_single', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('statement_nodes', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('statement_single', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    local procedure MorePaths(var P: List of [Text])
    begin
        P.Add('namespace::*');
        P.Add('ancestor-or-self::*');
        P.Add('following::*');
        P.Add('preceding::*');
        P.Add('name()');
        P.Add('local-name()');
        P.Add('position()');
        P.Add('last()');
        P.Add('not(.)');
        P.Add('''lit''');
        P.Add('$v');
    end;

    // Kind 0 = XmlNode holding an attribute, 1 = XmlAttribute. Meth 0 = SelectNodes, 1 = SelectSingleNode.
    // Mgr 0 = none, 1 = never-assigned manager, 2 = manager with the prefix m. Result: the answer, then the output as it was.
    local procedure Select(Kind: Integer; Meth: Integer; Mgr: Integer; Used: Boolean; P: Text): Text
    var
        N: XmlNode;
        A: XmlAttribute;
        L: XmlNodeList;
        F: XmlNode;
        UM: XmlNamespaceManager;
        BM: XmlNamespaceManager;
        Ok: Boolean;
    begin
        BM.AddNamespace('m', 'urn:n');
        if Kind = 0 then
            NodeX(N)
        else
            AttrX(A);
        Doc.SelectNodes('//c', L);
        Doc.SelectSingleNode('//c', F);
        if Used then begin
            if (Kind = 0) and (Meth = 0) and (Mgr = 0) then Ok := N.SelectNodes(P, L);
            if (Kind = 0) and (Meth = 0) and (Mgr = 1) then Ok := N.SelectNodes(P, UM, L);
            if (Kind = 0) and (Meth = 0) and (Mgr = 2) then Ok := N.SelectNodes(P, BM, L);
            if (Kind = 0) and (Meth = 1) and (Mgr = 0) then Ok := N.SelectSingleNode(P, F);
            if (Kind = 0) and (Meth = 1) and (Mgr = 1) then Ok := N.SelectSingleNode(P, UM, F);
            if (Kind = 0) and (Meth = 1) and (Mgr = 2) then Ok := N.SelectSingleNode(P, BM, F);
            if (Kind = 1) and (Meth = 0) and (Mgr = 0) then Ok := A.SelectNodes(P, L);
            if (Kind = 1) and (Meth = 0) and (Mgr = 1) then Ok := A.SelectNodes(P, UM, L);
            if (Kind = 1) and (Meth = 0) and (Mgr = 2) then Ok := A.SelectNodes(P, BM, L);
            if (Kind = 1) and (Meth = 1) and (Mgr = 0) then Ok := A.SelectSingleNode(P, F);
            if (Kind = 1) and (Meth = 1) and (Mgr = 1) then Ok := A.SelectSingleNode(P, UM, F);
            if (Kind = 1) and (Meth = 1) and (Mgr = 2) then Ok := A.SelectSingleNode(P, BM, F);
            exit(Format(Ok) + ':' + Format(L.Count()) + ':' + Format(F.IsXmlElement()));
        end;
        if (Kind = 0) and (Meth = 0) and (Mgr = 0) then asserterror N.SelectNodes(P, L);
        if (Kind = 0) and (Meth = 0) and (Mgr = 1) then asserterror N.SelectNodes(P, UM, L);
        if (Kind = 0) and (Meth = 0) and (Mgr = 2) then asserterror N.SelectNodes(P, BM, L);
        if (Kind = 0) and (Meth = 1) and (Mgr = 0) then asserterror N.SelectSingleNode(P, F);
        if (Kind = 0) and (Meth = 1) and (Mgr = 1) then asserterror N.SelectSingleNode(P, UM, F);
        if (Kind = 0) and (Meth = 1) and (Mgr = 2) then asserterror N.SelectSingleNode(P, BM, F);
        if (Kind = 1) and (Meth = 0) and (Mgr = 0) then asserterror A.SelectNodes(P, L);
        if (Kind = 1) and (Meth = 0) and (Mgr = 1) then asserterror A.SelectNodes(P, UM, L);
        if (Kind = 1) and (Meth = 0) and (Mgr = 2) then asserterror A.SelectNodes(P, BM, L);
        if (Kind = 1) and (Meth = 1) and (Mgr = 0) then asserterror A.SelectSingleNode(P, F);
        if (Kind = 1) and (Meth = 1) and (Mgr = 1) then asserterror A.SelectSingleNode(P, UM, F);
        if (Kind = 1) and (Meth = 1) and (Mgr = 2) then asserterror A.SelectSingleNode(P, BM, F);
        exit(ErrorOf() + ':' + Format(L.Count()) + ':' + Format(F.IsXmlElement()));
    end;

    // Every path, receiver, method, manager and form of the matrix gives the same answer: false (the statement form
    // raises NotSupportedOperation) and the list (2 nodes) and the node (an element) as they were.
    local procedure AllSame(Used: Boolean): Text
    var
        Paths: List of [Text];
        P: Text;
        Kind: Integer;
        Meth: Integer;
        Mgr: Integer;
        Seen: Text;
        R: Text;
    begin
        MorePaths(Paths);
        foreach P in Paths do
            for Kind := 0 to 1 do
                for Meth := 0 to 1 do
                    for Mgr := 0 to 2 do begin
                        R := Select(Kind, Meth, Mgr, Used, P);
                        if StrPos(Seen, '[' + R + ']') = 0 then
                            Seen += '[' + R + ']';
                    end;
        exit(Seen);
    end;

    [Test]
    procedure More_Paths_Every_Receiver_Method_Manager()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('used', AllSame(true));
        Observer.Observe('statement', AllSame(false));
        Observer.Expect('used', '[No:2:Yes]');
        Observer.Expect('statement', '[The requested operation is not supported.|NotSupportedOperation:2:Yes]');
        Observer.Verify();
    end;

    [Test]
    procedure Unassigned_Attribute_Clear_States()
    var
        Observer: Codeunit "Probe Observer";
        A: XmlAttribute;
        Root: XmlElement;
        L: XmlNodeList;
        F: XmlNode;
        Ok: Boolean;
        St: Integer;
        Meth: Integer;
        Seen: Text;
        R: Text;
    begin
        // St 0 = never assigned, 1 = after a Get that found nothing, 2 = Clear of never assigned, 3 = Clear after the miss.
        for St := 0 to 3 do
            for Meth := 0 to 1 do begin
                Clear(A);
                Load();
                Doc.GetRoot(Root);
                if St in [1, 3] then
                    Ok := Root.Attributes().Get('nope', A);
                if St in [2, 3] then
                    Clear(A);
                if Meth = 0 then begin
                    asserterror Ok := A.SelectNodes('.', L);
                    R := 'used ' + ErrorOf();
                    asserterror A.SelectNodes('..', L);
                    R += ' stmt ' + ErrorOf();
                end else begin
                    asserterror Ok := A.SelectSingleNode('.', F);
                    R := 'used ' + ErrorOf();
                    asserterror A.SelectSingleNode('..', F);
                    R += ' stmt ' + ErrorOf();
                end;
                if StrPos(Seen, '[' + R + ']') = 0 then
                    Seen += '[' + R + ']';
            end;
        Observer.Observe('states', Seen);
        Observer.Expect('states', '[used Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized stmt Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized]');
        Observer.Verify();
    end;

    [Test]
    procedure Output_Left_Empty_Stays_Empty()
    var
        Observer: Codeunit "Probe Observer";
        A: XmlAttribute;
        L: XmlNodeList;
        F: XmlNode;
        R: Text;
    begin
        // A list a query left empty, a cleared list, a node a query did not find and a cleared node: all four stay as they were.
        AttrX(A);
        if Doc.SelectNodes('//zzz', L) then;
        R := Format(A.SelectNodes('..', L)) + ':' + Format(L.Count());
        Doc.SelectNodes('//c', L);
        Clear(L);
        R += ' ' + Format(A.SelectNodes('..', L)) + ':' + Format(L.Count());
        if Doc.SelectSingleNode('//zzz', F) then;
        R += ' ' + Format(A.SelectSingleNode('..', F)) + ':' + Format(F.IsXmlElement());
        Doc.SelectSingleNode('//c', F);
        Clear(F);
        R += ' ' + Format(A.SelectSingleNode('..', F)) + ':' + Format(F.IsXmlElement());
        Observer.Observe('empty_outputs', R);
        Observer.Expect('empty_outputs', 'No:0 No:0 No:No No:No');
        Observer.Verify();
    end;
}
