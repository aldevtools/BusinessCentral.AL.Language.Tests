// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-add-method
// Scope: in-scope. XmlDocument.Add and XmlDocument.AddFirst of an XmlNode and of an XmlElement that were never assigned, and the
//   number of children of the document after each call; a control that adds an assigned element.
//   WdXmlEmptyNsAndUnassigned.al pins XmlElement.Add of an unassigned node, not a document.
// Fixtures used: Probe Observer (codeunit 69160); own object codeunit 82994 "Xml Doc Add Unassigned"
// Probe: from al-runner issue 8084 (an unassigned XmlNode as XML content). A mutation that drops the assignment of the root
//   node leaves it unassigned before XmlDocument.Add. Each unassigned handle is a local of the try function that uses it and is
//   never passed as a parameter, so an error can only come from the Add or AddFirst call.
// Facts (measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three):
//   - XmlDocument.Add and AddFirst of an XmlNode never assigned raise 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not
//     initialized.' (NotInitialized); of an XmlElement never assigned the same for NavXmlElement. The Add or AddFirst call itself
//     raises the error, since nothing unassigned is passed as a parameter. The document has 0 children after each failed call.
//   - Control: adding an assigned element node gives the document one child.
// BC versions: 27, 28, 29 by CI
codeunit 82994 "Xml Doc Add Unassigned"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryAddUnassignedNode(var Doc: XmlDocument)
    var
        Node: XmlNode;
    begin
        Doc.Add(Node);
    end;

    [TryFunction]
    local procedure TryAddFirstUnassignedNode(var Doc: XmlDocument)
    var
        Node: XmlNode;
    begin
        Doc.AddFirst(Node);
    end;

    [TryFunction]
    local procedure TryAddUnassignedElement(var Doc: XmlDocument)
    var
        Element: XmlElement;
    begin
        Doc.Add(Element);
    end;

    [TryFunction]
    local procedure TryAddFirstUnassignedElement(var Doc: XmlDocument)
    var
        Element: XmlElement;
    begin
        Doc.AddFirst(Element);
    end;

    [TryFunction]
    local procedure TryAddNode(var Doc: XmlDocument; Node: XmlNode)
    begin
        Doc.Add(Node);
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
    begin
        Doc := XmlDocument.Create();
        ClearLastError();
        if TryAddUnassignedNode(Doc) then
            Observer.Observe('add_node', 'ok')
        else
            Observer.ObserveError('add_node');
        Observer.Observe('add_node|children after', Children(Doc));
        Doc := XmlDocument.Create();
        ClearLastError();
        if TryAddFirstUnassignedNode(Doc) then
            Observer.Observe('addfirst_node', 'ok')
        else
            Observer.ObserveError('addfirst_node');
        Observer.Observe('addfirst_node|children after', Children(Doc));
        Doc := XmlDocument.Create();
        ClearLastError();
        if TryAddUnassignedElement(Doc) then
            Observer.Observe('add_element', 'ok')
        else
            Observer.ObserveError('add_element');
        Observer.Observe('add_element|children after', Children(Doc));
        Doc := XmlDocument.Create();
        ClearLastError();
        if TryAddFirstUnassignedElement(Doc) then
            Observer.Observe('addfirst_element', 'ok')
        else
            Observer.ObserveError('addfirst_element');
        Observer.Observe('addfirst_element|children after', Children(Doc));
        Observer.Expect('add_node|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('add_node|code', 'NotInitialized');
        Observer.Expect('add_node|children after', '0');
        Observer.Expect('addfirst_node|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('addfirst_node|code', 'NotInitialized');
        Observer.Expect('addfirst_node|children after', '0');
        Observer.Expect('add_element|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('add_element|code', 'NotInitialized');
        Observer.Expect('add_element|children after', '0');
        Observer.Expect('addfirst_element|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('addfirst_element|code', 'NotInitialized');
        Observer.Expect('addfirst_element|children after', '0');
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
        if TryAddNode(Doc, Node) then
            Observer.Observe('add_node', 'ok children=' + Children(Doc))
        else
            Observer.ObserveError('add_node');
        Observer.Expect('add_node', 'ok children=1');
        Observer.Verify();
    end;
}
