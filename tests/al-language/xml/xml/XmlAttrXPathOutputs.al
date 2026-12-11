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
}
