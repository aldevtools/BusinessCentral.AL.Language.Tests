// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-add-method
// Scope: in-scope. XmlDocument.Add and XmlDocument.AddFirst of an XmlNode and of an XmlElement that were never assigned; a control
//   that adds an assigned element. WdXmlEmptyNsAndUnassigned.al pins XmlElement.Add of an unassigned node, not a document.
// Fixtures used: Probe Observer (codeunit 69160); own object codeunit 82994 "Xml Doc Add Unassigned"
// Probe: from al-runner issue 8084 (an unassigned XmlNode as XML content). A mutation that drops the assignment of the root
//   node leaves it unassigned before XmlDocument.Add.
// Facts (this file run as it stands on BC 28.4 (Linux host, W1); this pull request's CI checks 27.5, 28.5 and 29.0):
//   - XmlDocument.Add and AddFirst of an XmlNode never assigned raise 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not
//     initialized.' (NotInitialized); Add of an XmlElement never assigned raises the same for NavXmlElement. Control: adding an
//     assigned element node gives the document one child.
// BC versions: 27, 28, 29 by CI
codeunit 82994 "Xml Doc Add Unassigned"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryAddNode(var Doc: XmlDocument; Node: XmlNode; First: Boolean)
    begin
        if First then
            Doc.AddFirst(Node)
        else
            Doc.Add(Node);
    end;

    [TryFunction]
    local procedure TryAddElement(var Doc: XmlDocument; Element: XmlElement)
    begin
        Doc.Add(Element);
    end;

    local procedure Children(Doc: XmlDocument): Text
    begin
        exit(Format(Doc.GetChildNodes().Count()));
    end;

    [Test]
    procedure Document_Add_UnassignedNode()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Node: XmlNode;
        Element: XmlElement;
    begin
        Doc := XmlDocument.Create();
        ClearLastError();
        if TryAddNode(Doc, Node, false) then
            Observer.Observe('add_node', 'ok children=' + Children(Doc))
        else
            Observer.ObserveError('add_node');
        Doc := XmlDocument.Create();
        ClearLastError();
        if TryAddNode(Doc, Node, true) then
            Observer.Observe('addfirst_node', 'ok children=' + Children(Doc))
        else
            Observer.ObserveError('addfirst_node');
        Doc := XmlDocument.Create();
        ClearLastError();
        if TryAddElement(Doc, Element) then
            Observer.Observe('add_element', 'ok children=' + Children(Doc))
        else
            Observer.ObserveError('add_element');
        Observer.Expect('add_node|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('add_node|code', 'NotInitialized');
        Observer.Expect('addfirst_node|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('addfirst_node|code', 'NotInitialized');
        Observer.Expect('add_element|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('add_element|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Add_AssignedNode_Control()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Node: XmlNode;
    begin
        Doc := XmlDocument.Create();
        Node := XmlElement.Create('root').AsXmlNode();
        ClearLastError();
        if TryAddNode(Doc, Node, false) then
            Observer.Observe('add_node', 'ok children=' + Children(Doc))
        else
            Observer.ObserveError('add_node');
        Observer.Expect('add_node', 'ok children=1');
        Observer.Verify();
    end;
}
